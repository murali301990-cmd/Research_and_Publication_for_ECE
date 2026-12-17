import nextVitals from "eslint-config-next/core-web-vitals";
import nextTs from "eslint-config-next/typescript";

const eslintConfig = [
  ...nextVitals,
  ...nextTs,
  { ignores: [".next/**", "node_modules/**", "out/**", "dist/**", "release/**", "Dist_Portable_Package/**", "src/electron/**", "next-env.d.ts"] },
];

export default eslintConfig;
