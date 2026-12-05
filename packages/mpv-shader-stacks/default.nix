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
        [ "Restore_CNN_${restore}" "Upscale_CNN_x2_${restore}" "Restore_CNN_${small}" ]
        [ ]
      )
      (mkStack "double soft" "B+B"
        [ "Restore_CNN_Soft_${restore}" "Upscale_CNN_x2_${restore}" ]
        [ "Restore_CNN_Soft_${small}" ]
      )
      (mkStack "denoise+sharp" "C+A" [ "Upscale_Denoise_CNN_x2_${restore}" ] [ "Restore_CNN_${small}" ])
    ];

  cunnyTiers = [
    {
      tier = "8x32";
      label = "max";
      recommendation = "high end";
      variants = [ "DS" ];
    }
    {
      tier = "4x32";
      label = "ultra";
      recommendation = "high end";
    }
    {
      tier = "4x24";
      label = "high";
      recommendation = "high-mid";
    }
    {
      tier = "4x16";
      label = "medium";
      recommendation = "mid";
    }
    {
      tier = "4x12";
      label = "light";
      recommendation = "low-mid";
    }
    {
      tier = "3x12";
      label = "lighter";
      recommendation = "low";
    }
    {
      tier = "2x12";
      label = "minimal";
      recommendation = "low";
    }
    {
      tier = "fast";
      label = "fast";
      recommendation = "very low";
    }
    {
      tier = "faster";
      label = "faster";
      recommendation = "very low";
    }
    {
      tier = "veryfast";
      label = "fastest";
      recommendation = "potato";
      variants = [ "SOFT" ];
    }
  ];

  cunnyVariant = variant: if variant == "DS" then "detail" else "soft";

  cunnyRecommended = [
    "4x32 DS"
    "4x16 DS"
    "2x12 DS"
    "veryfast SOFT"
  ];

  cunnyStacks =
    cunnyTiers
    |> lib.concatMap (
      {
        tier,
        label,
        recommendation,
        variants ? [
          "DS"
          "SOFT"
        ],
      }:
      map (
        variant:
        let
          mark = "${tier} ${variant}" |> recommendedMarker cunnyRecommended;
        in
        {
          name = "CuNNy ${label} ${cunnyVariant variant} (${tier} ${variant}) (${recommendation})${mark}";
          shaders = [ (cunnyShader "${lib.toLower variant}/CuNNy-${tier}-${variant}") ];
        }
      ) variants
    );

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
