import { createRequire } from "node:module"
import propertyGroups from 'stylelint-config-recess-order/groups'

const require = createRequire(import.meta.url)
const gdsCssRules = require("stylelint-config-gds/css-rules.js").rules
const gdsScssRules = require("stylelint-config-gds/scss-rules.js").rules

// Removed in Stylelint 18 but still set by stylelint-config-gds.
delete gdsCssRules["declaration-block-single-line-max-declarations"]

export default {
  // stylelint-config-gds/scss can't be resolved by Stylelint 18 (extensionless
  // relative extends), so its rules are applied below instead.
  extends: ["stylelint-config-standard-scss", "stylelint-config-recess-order"],
  plugins: ["stylelint-order"],
  rules: {
    ...gdsCssRules,
    ...gdsScssRules,
    // Configure the rule manually.
    "order/properties-order": propertyGroups.map((group) => ({
      ...group,
      emptyLineBefore: "always",
      noEmptyLineBetween: true,
    })),
    // Stylelint 17 resolves nesting per the CSS spec, so SCSS BEM suffixes
    // like `&__item` are read as type selectors (`__item.block`). The rule is
    // documented as CSS-only, so disable it for our SCSS.
    "selector-no-qualifying-type": null,
    "value-keyword-case": [
      "lower",
      {
        camelCaseSvgKeywords: true,
      },
    ],
  },
};
