{ kdePackages, inputs }:
kdePackages.oxygen-icons.overrideAttrs (_: {
  version = "unstable-${builtins.substring 0 7 inputs.oxygen-icons.result.revision}";

  src = inputs.oxygen-icons.result;
})
