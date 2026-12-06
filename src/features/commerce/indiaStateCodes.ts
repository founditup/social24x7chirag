const stateAliases: Record<string, string> = {
  AN: "AN", ANDAMANNICOBARISLANDS: "AN",
  AP: "AP", ANDHRAPRADESH: "AP",
  AR: "AR", ARUNACHALPRADESH: "AR",
  AS: "AS", ASSAM: "AS",
  BR: "BR", BIHAR: "BR",
  CH: "CH", CHANDIGARH: "CH",
  CG: "CG", CT: "CG", CHHATTISGARH: "CG",
  DN: "DN", DD: "DN", DADRAANDNAGARHAVELIANDDAMANANDDIU: "DN",
  DL: "DL", DELHI: "DL", NCTOFDELHI: "DL",
  GA: "GA", GOA: "GA",
  GJ: "GJ", GUJARAT: "GJ",
  HR: "HR", HARYANA: "HR",
  HP: "HP", HIMACHALPRADESH: "HP",
  JK: "JK", JAMMUANDKASHMIR: "JK",
  JH: "JH", JHARKHAND: "JH",
  KA: "KA", KARNATAKA: "KA",
  KL: "KL", KERALA: "KL",
  LA: "LA", LADAKH: "LA",
  LD: "LD", LAKSHADWEEP: "LD",
  MP: "MP", MADHYAPRADESH: "MP",
  MH: "MH", MAHARASHTRA: "MH",
  MN: "MN", MANIPUR: "MN",
  ML: "ML", MEGHALAYA: "ML",
  MZ: "MZ", MIZORAM: "MZ",
  NL: "NL", NAGALAND: "NL",
  OD: "OD", OR: "OD", ODISHA: "OD", ORISSA: "OD",
  PY: "PY", PUDUCHERRY: "PY", PONDICHERRY: "PY",
  PB: "PB", PUNJAB: "PB",
  RJ: "RJ", RAJASTHAN: "RJ",
  SK: "SK", SIKKIM: "SK",
  TN: "TN", TAMILNADU: "TN",
  TS: "TS", TG: "TS", TELANGANA: "TS",
  TR: "TR", TRIPURA: "TR",
  UP: "UP", UTTARPRADESH: "UP",
  UK: "UK", UA: "UK", UTTARAKHAND: "UK", UTTARANCHAL: "UK",
  WB: "WB", WESTBENGAL: "WB",
};

export function normalizeIndiaStateCode(value: string): string | null {
  const key = value.trim().toUpperCase().replace(/[^A-Z]/g, "");
  return key ? stateAliases[key] ?? null : null;
}

export function requireIndiaStateCode(value: string): string {
  const code = normalizeIndiaStateCode(value);
  if (!code) throw new Error("Select a valid Indian state or union territory.");
  return code;
}
