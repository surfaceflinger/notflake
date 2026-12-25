{
  anime4k,
  cunny,
  lib,
  writeTextFile,
  ...
}:
let
  anime4kShader = name: "${anime4k}/Anime4K_${name}.glsl";
  cunnyShader = name: "${cunny}/share/mpv-shaders/CuNNy/${name}.glsl";

  anime4kDownscale = [
    (anime4kShader "AutoDownscalePre_x2")
    (anime4kShader "AutoDownscalePre_x4")
  ];

  recommendedMarker = recommended: key: if lib.elem key recommended then " (R)" else "";

  anime4kRecommended = [
    "HQ A+A"
    "Fast A"
  ];

  anime4kStacks =
    quality: restore: small:
    let
      recommendation = if quality == "HQ" then "high end" else "low end";
      mkStack = label: variant: pre: post: {
        name = "Anime4K ${label} (${variant} ${quality}) (${recommendation})${
          "${quality} ${variant}" |> recommendedMarker anime4kRecommended
        }";
        shaders = [
          (anime4kShader "Clamp_Highlights")
        ]
        ++ map anime4kShader pre
        ++ anime4kDownscale
        ++ map anime4kShader (post ++ [ "Upscale_CNN_x2_${small}" ]);
      };
    in
    [
      (mkStack "sharp" "A" [ "Restore_CNN_${restore}" "Upscale_CNN_x2_${restore}" ] [ ])
      (mkStack "soft" "B" [ "Restore_CNN_Soft_${restore}" "Upscale_CNN_x2_${restore}" ] [ ])
      (mkStack "denoise" "C" [ "Upscale_Denoise_CNN_x2_${restore}" ] [ ])
      (mkStack "double sharp" "A+A"
        [ "Restore_CNN_${restore}" "Upscale_CNN_x2_${restore}" ]
        [ "Restore_CNN_${small}" ]
      )
      (mkStack "double soft" "B+B"
        [ "Restore_CNN_Soft_${restore}" "Upscale_CNN_x2_${restore}" ]
        [ "Restore_CNN_Soft_${small}" ]
      )
      (mkStack "denoise+sharp" "C+A" [ "Upscale_Denoise_CNN_x2_${restore}" ] [ "Restore_CNN_${small}" ])
    ];

  cunnyVariant = variant: if variant == "DS" then "detail" else "soft";

  cunnyRecommended = [
    "4x32 DS"
    "4x16 DS"
    "2x12 DS"
    "veryfast SOFT"
  ];

  cunnyStacks =
    let
      both = [
        "DS"
        "SOFT"
      ];
      mkTier =
        tier: label: recommendation: variants:
        map (
          variant:
          let
            mark = "${tier} ${variant}" |> recommendedMarker cunnyRecommended;
          in
          {
            name = "CuNNy ${label} ${cunnyVariant variant} (${tier} ${variant}) (${recommendation})${mark}";
            shaders = [ (cunnyShader "${lib.toLower variant}/CuNNy-${tier}-${variant}") ];
          }
        ) variants;
    in
    lib.concatLists [
      (mkTier "8x32" "max" "high end" [ "DS" ])
      (mkTier "4x32" "ultra" "high end" both)
      (mkTier "4x24" "high" "high-mid" both)
      (mkTier "4x16" "medium" "mid" both)
      (mkTier "4x12" "light" "low-mid" both)
      (mkTier "3x12" "lighter" "low" both)
      (mkTier "2x12" "minimal" "low" both)
      (mkTier "fast" "fast" "very low" both)
      (mkTier "faster" "faster" "very low" both)
      (mkTier "veryfast" "fastest" "potato" [ "SOFT" ])
    ];

  stacks = anime4kStacks "HQ" "VL" "M" ++ anime4kStacks "Fast" "M" "S" ++ cunnyStacks;
in
writeTextFile {
  name = "mpv-shader-stacks";
  destination = "/share/mpv/scripts/shader-stacks.lua";

  text = ''
    local input = require("mp.input")
    local utils = require("mp.utils")
    local stacks = utils.parse_json([==[
    ${builtins.toJSON stacks}
    ]==])

    local selected = 1

    local function apply(index)
      local stack = stacks[index]
      mp.commandv("change-list", "glsl-shaders", "set", table.concat(stack.shaders, ":"))
      mp.osd_message("Shader stack: " .. stack.name)
      selected = index
    end

    mp.add_key_binding(nil, "select", function()
      local items = {}
      for index, stack in ipairs(stacks) do
        items[index] = stack.name
      end
      input.select({
        prompt = "Shader stack: ",
        items = items,
        default_item = selected,
        submit = apply,
      })
    end)
  '';

  passthru.scriptName = "shader-stacks.lua";

  meta.description = "Selectable Anime4K and CuNNy shader stacks for mpv";
}
