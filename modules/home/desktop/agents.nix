{
  inputs,
  lib,
  pkgs,
  ...
}:
let
  instructions = ''
    - When you encounter a file reference (e.g., @rules/general.md), read it on a need-to-know basis. They're relevant to the SPECIFIC task at hand.
    - When writing scripts, use nix shell shebangs.
    - You can access any tool that's missing in $PATH by using nix commands, eg. nix run.
    - You can locate any binary with `nix-locate bin/<name>`, e.g. `nix-locate bin/vi`.
    - On $PATH you already have node, python3 and jaq for processing stuff.
    - Try to use grep, head, tail etc. when appropriate when running commands to save tokens on file, log reads etc.
    - For web search use the kagi search tool. For library docs use context7.
    - For Qt API questions use the qt-docs MCP. For C++ standard library questions use the cppreference MCP.
    - If the github MCP tools aren't enough, use the gh cli; it's on $PATH and already authenticated.
    - If you want to do stuff in an external directory, eg. to untar something, you have always-allow access to /tmp/opencode/*
    - Wrap git commit message bodies at 72 columns
    - Prioritize simplicity and maintainability over complexity
    - Follow best practices without over-engineering
    - Write self-explanatory code. A comment is only a non-obvious why the code cannot show, one line, in English; anything longer belongs in the commit message
    - Never narrate the change, the fix, the old behavior or your own steps ("previously", "now", "changed to", "had to add", "this changed in nixpkgs"), and never explain code the diff removed. The code shows the current state; git blame finds the why
    - Avoid em-dashes
    - Challenge proposals when you have a better alternative
    - Never push to a remote automatically; only push when explicitly asked
    - Keep responses concise and actionable
    - Avoid sloppy AI prose (as if this was going to help lmao)
    - Don't invent low-level composites (socket + lock, two-field wrapper classes); reuse the library or fix the design
    - Don't add checks for invariants the code or types already guarantee, like re-verifying a list you just sorted; encode it in a type or omit it
    - Don't keep helpers alive only because a facade or a test calls them, and don't name one-use closures, structs or interfaces
    - Every test must guard real behavior; delete tests of what does not happen (`assert_not_called`, "not in output") and tests of metrics or log lines
    - Return typed values, not side-channel dicts with extra fields; drop the fields nobody needs
    - Name things plainly (`connect`, `Connection`); no thesaurus synonyms, no cryptic abbreviations
    - Never parse or escape structured data with regex or replace chains; use the proper parser
    - No enterprise patterns (factories, DI, layers) in a program that fits in a few files, and no bespoke config framework on top of the runtime's own config
    - No hidden runtime switches: an env var that silently changes behavior belongs in a documented option or nowhere
    - No options-bag structs that fake named parameters or dodge versioning with fields nobody reads; pass the arguments
    - No locks or concurrency you don't measurably need
  '';

  skills = {
    qt-cpp-review = "${inputs.qt-agent-skills.result}/skills/qt-cpp-review";
    qt-qml-review = "${inputs.qt-agent-skills.result}/skills/qt-qml-review";
  };
  commitRule =
    example:
    ''- When committing, commit message should on the bottom contain: "Assisted-by: harness:modelslug", eg. "Assisted-by: ${example}"''
    + "\n";
in
{
  programs = {
    mcp = {
      enable = true;
      servers = {
        context7.url = "https://mcp.context7.com/mcp";
        github.command = lib.getExe' pkgs.github-mcp-wrapper "github-mcp-wrapper";
        opentofu.url = "https://mcp.opentofu.org/mcp";
        probook.url = "http://probook:45818/mcp";
        qt-docs = {
          url = "https://qt-docs-mcp.qt.io/mcp";
          headers."Content-Type" = "application/json";
        };
        cppreference.command = lib.getExe pkgs.cpp-mcp;
        chrome-devtools = {
          command = "npx";
          args = [
            "-y"
            "chrome-devtools-mcp@1.14.0"
            "--no-usage-statistics"
            "--no-performance-crux"
            "--browserUrl=http://127.0.0.1:9222"
          ];
        };
        kagi = {
          command = lib.getExe inputs.kagi-cli.result.packages.${pkgs.stdenv.hostPlatform.system}.default;
          args = [
            "mcp"
            "--default-output"
            "toon"
            "--tools"
            "kagi_search,kagi_batch_search"
          ];
        };
      };
    };

    opencode = {
      enableMcpIntegration = true;
      inherit skills;
      context = ''
        - Always use opencode's read, write, and edit tools for file access; only use python or shell when no tool fits. Opencode edits go through the formatter; shell edits bypass it.
      ''
      + commitRule "OpenCode:claude-opus-5-5"
      + instructions;
    };

    antigravity-cli = {
      enableMcpIntegration = true;
      inherit skills;
      context.AGENTS = ''
        - Always use agy's view_file and write_to_file tools for file access; only use run_command when no tool fits.
      ''
      + commitRule "agy:gemini-3.1-pro"
      + instructions;
    };
  };
}
