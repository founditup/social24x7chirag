-- Ensure every buyer/seller business conversation has an open work assignment
-- at creation time. The storefront owner remains the durable fallback assignee;
-- explicit employee assignments are never overwritten.
create or replace function private.ensure_order_business_conversation(target_order uuid)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  order_row record;
  conversation_id uuid;
  owner_membership_id uuid;
begin
  select
    commerce_order.customer_id,
    commerce_order.storefront_id,
    storefront.owner_id as seller_id
  into order_row
  from public.orders commerce_order
  join public.storefronts storefront on storefront.id = commerce_order.storefront_id
  where commerce_order.id = target_order;

  if not found then
    raise exception 'Order not found.';
  end if;

  select membership.id
  into owner_membership_id
  from public.storefront_team_memberships membership
  where membership.storefront_id = order_row.storefront_id
    and membership.identity_kind = 'owner_personal'
    and membership.auth_user_id = order_row.seller_id
    and membership.status = 'verified'
  order by membership.created_at
  limit 1;

  if owner_membership_id is null then
    raise exception 'Storefront owner membership is unavailable.' using errcode = '23514';
  end if;

  insert into public.conversations (
    kind,
    storefront_id,
    business_customer_id,
    business_context,
    created_by
  ) values (
    'business',
    order_row.storefront_id,
    order_row.customer_id,
    'buyer_seller',
    order_row.customer_id
  )
  on conflict (storefront_id, business_customer_id, business_context) where kind = 'business'
  do update set updated_at = public.conversations.updated_at
  returning id into conversation_id;

  insert into public.conversation_participants (conversation_id, user_id)
  values
    (conversation_id, order_row.customer_id),
    (conversation_id, order_row.seller_id)
  on conflict do nothing;

  insert into public.business_conversation_assignments (
    conversation_id,
    storefront_id,
    assignee_membership_id,
    status,
    assigned_by,
    assigned_at
  ) values (
    conversation_id,
    order_row.storefront_id,
    owner_membership_id,
    'open',
    order_row.seller_id,
    now()
  )
  on conflict (conversation_id) do nothing;

  return conversation_id;
end;
$$;

revoke all on function private.ensure_order_business_conversation(uuid) from public, anon, authenticated;

-- Repair conversations created after the original one-time assignment backfill.
insert into public.business_conversation_assignments (
  conversation_id,
  storefront_id,
  assignee_membership_id,
  status,
  assigned_by,
  assigned_at
)
select
  conversation.id,
  conversation.storefront_id,
  owner_member.id,
  'open',
  storefront.owner_id,
  conversation.created_at
from public.conversations conversation
join public.storefronts storefront on storefront.id = conversation.storefront_id
join public.storefront_team_memberships owner_member
  on owner_member.storefront_id = conversation.storefront_id
 and owner_member.identity_kind = 'owner_personal'
 and owner_member.auth_user_id = storefront.owner_id
 and owner_member.status = 'verified'
where conversation.kind = 'business'
  and conversation.business_context = 'buyer_seller'
on conflict (conversation_id) do nothing;

-- A storefront owner may always reply to an open conversation they own. Work
-- identities still require both the active assignment and reply permission.
create or replace function private.can_reply_business_assignment(target_conversation uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.conversations conversation
    join public.business_conversation_assignments assignment
      on assignment.conversation_id = conversation.id
    join public.storefronts storefront
      on storefront.id = assignment.storefront_id
    left join public.storefront_team_memberships assignee
      on assignee.id = assignment.assignee_membership_id
    where conversation.id = target_conversation
      and conversation.kind = 'business'
      and conversation.business_context = 'buyer_seller'
      and assignment.status = 'open'
      and (
        storefront.owner_id = auth.uid()
        or (
          assignee.auth_user_id = auth.uid()
          and assignee.status = 'verified'
          and private.storefront_team_permission(
            assignment.storefront_id,
            'business_chat_reply'
          )
        )
      )
  );
$$;

revoke all on function private.can_reply_business_assignment(uuid) from public, anon;
grant execute on function private.can_reply_business_assignment(uuid) to authenticated;

-- Phone discovery must resolve to exactly one eligible account. Returning null
-- for zero or multiple matches avoids leaking which accounts share an identifier.
create or replace function public.start_business_customer_chat_by_phone(p_phone text)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  viewer uuid := auth.uid();
  member public.storefront_team_memberships%rowtype;
  normalized_phone text;
  customer_id uuid;
  customer_match_count bigint;
  conversation_id uuid;
  storefront_owner uuid;
  existing_assignment public.business_conversation_assignments%rowtype;
begin
  select * into member
  from public.storefront_team_memberships membership
  where membership.auth_user_id = viewer
    and membership.identity_kind = 'work'
    and membership.status = 'verified'
  limit 1;

  if member.id is null
    or not private.storefront_team_permission(member.storefront_id, 'business_chat_reply') then
    raise exception 'Business chat permission required.' using errcode = '42501';
  end if;

  if (
    select count(*)
    from private.business_customer_lookup_attempts attempt
    where attempt.actor_user_id = viewer
      and attempt.created_at > now() - interval '10 minutes'
  ) >= 10 then
    raise exception 'Too many customer lookup attempts. Try again later.' using errcode = '42501';
  end if;

  normalized_phone := private.normalize_login_phone(p_phone);
  if normalized_phone is null or p_phone ~ '[A-Za-z*%_]' then
    insert into private.business_customer_lookup_attempts(actor_user_id, storefront_id, matched)
    values (viewer, member.storefront_id, false);
    return null;
  end if;

  select
    count(distinct credential.user_id),
    (array_agg(distinct credential.user_id))[1]
  into customer_match_count, customer_id
  from private.account_phone_credentials credential
  join auth.users identity on identity.id = credential.user_id
  join public.profiles profile on profile.id = credential.user_id
  where credential.phone_e164 = normalized_phone
    and credential.is_legacy_shared = false
    and coalesce(identity.raw_app_meta_data ->> 'account_type', '') <> 'business_employee';

  if customer_match_count <> 1 then
    customer_id := null;
  end if;

  insert into private.business_customer_lookup_attempts(actor_user_id, storefront_id, matched)
  values (viewer, member.storefront_id, customer_id is not null);
  if customer_id is null then return null; end if;

  select storefront.owner_id into storefront_owner
  from public.storefronts storefront
  where storefront.id = member.storefront_id
    and storefront.active
    and storefront.verification_status = 'approved';
  if storefront_owner is null then
    raise exception 'Verified storefront is unavailable.' using errcode = '42501';
  end if;

  insert into public.conversations (
    kind, storefront_id, business_customer_id, business_context, created_by
  ) values (
    'business', member.storefront_id, customer_id, 'buyer_seller', storefront_owner
  )
  on conflict (storefront_id, business_customer_id, business_context) where kind = 'business'
  do update set updated_at = public.conversations.updated_at
  returning id into conversation_id;

  select * into existing_assignment
  from public.business_conversation_assignments assignment
  where assignment.conversation_id = conversation_id
  for update;
  if existing_assignment.assignee_membership_id is not null
    and existing_assignment.assignee_membership_id <> member.id
    and existing_assignment.status = 'open' then
    raise exception 'This customer conversation is already assigned.' using errcode = '23505';
  end if;

  insert into public.conversation_participants (conversation_id, user_id)
  values (conversation_id, customer_id), (conversation_id, storefront_owner), (conversation_id, viewer)
  on conflict do nothing;

  insert into public.business_conversation_assignments (
    conversation_id, storefront_id, assignee_membership_id, status, assigned_by, assigned_at
  ) values (
    conversation_id, member.storefront_id, member.id, 'open', viewer, now()
  )
  on conflict (conversation_id) do update set
    assignee_membership_id = excluded.assignee_membership_id,
    status = 'open',
    assigned_by = viewer,
    assigned_at = now(),
    resolved_by = null,
    resolved_at = null,
    version = public.business_conversation_assignments.version + 1,
    updated_at = now();

  insert into public.business_conversation_assignment_events (
    conversation_id, storefront_id, previous_assignee_membership_id,
    assignee_membership_id, actor_user_id, event_type
  ) values (
    conversation_id, member.storefront_id, existing_assignment.assignee_membership_id,
    member.id, viewer,
    case when existing_assignment.conversation_id is null then 'assigned' else 'reassigned' end
  );

  insert into public.storefront_team_audit_events (
    storefront_id, membership_id, actor_user_id, event_type, detail
  ) values (
    member.storefront_id, member.id, viewer,
    case when existing_assignment.conversation_id is null then 'assigned' else 'reassigned' end,
    jsonb_build_object('conversationId', conversation_id)
  );

  return conversation_id;
end;
$$;

revoke all on function public.start_business_customer_chat_by_phone(text) from public, anon;
grant execute on function public.start_business_customer_chat_by_phone(text) to authenticated;
