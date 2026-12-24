{
  agent-skills-nix,
  aws-agent-toolkit,
  nixpkgs,
  openai-skills,
  quarkus-skills,
  awesome-copilot,
  jbang-agent-skills,
  softaworks-agent-toolkit,
  cloudflare-security-audit-skill,
  caveman,
  qmd,
  tui-design-skill,
  chrome-devtools-mcp,
  gh-stack,
  updatecli-skills,
}:
{ ... }:
let
  lib = nixpkgs.lib;
  pkgs = import nixpkgs { system = "x86_64-linux"; };
  awesomeCopilotSource = pkgs.runCommandLocal "awesome-copilot-agent-skills" { } ''
    mkdir -p "$out"
    cp -a ${awesome-copilot}/skills "$out/skills"
    chmod -R u+w "$out/skills"
    rm -rf "$out/skills/chrome-devtools"
  '';
  # Flatten every skill directory; the assertion below rejects duplicate names.
  # AWS skills not installed: some exceed pi's 1024-character description limit and are unused.
  awsExcludedSkillNames = [ "aws-ai-ml" ];
  awsSkillsRoot = builtins.toPath "${aws-agent-toolkit}/skills";
  findSkillDirectories =
    root:
    let
      entries = builtins.readDir root;
      childDirectories = lib.filterAttrs (_: kind: kind == "directory") entries;
      descendants = lib.concatMap (name: findSkillDirectories (root + "/${name}")) (
        builtins.attrNames childDirectories
      );
      current = lib.optional (builtins.pathExists (root + "/SKILL.md")) {
        name = builtins.unsafeDiscardStringContext (builtins.baseNameOf root);
        source = root;
      };
    in
    current ++ descendants;
  awsSkillDirectories = lib.filter (skill: !(builtins.elem skill.name awsExcludedSkillNames)) (
    findSkillDirectories awsSkillsRoot
  );
  awsSkillNames = map (skill: skill.name) awsSkillDirectories;
  awesomeCopilotSkillNames = [
    "codeql"
    "create-readme"
    "github-actions-efficiency"
    "github-actions-hardening"
    "github-actions-runtime-upgrade-conventions"
    "github-issues"
    "java-development"
    "lean-comments"
    "quarkus-application-development"
    "quarkus-native-and-container"
  ];
  softaworksSkillNames = [
    "agent-md-refactor"
    "excalidraw"
    "humanizer"
    "professional-communication"
    "writing-clearly-and-concisely"
  ];
  agentSkillNames =
    awsSkillNames
    ++ awesomeCopilotSkillNames
    ++ softaworksSkillNames
    ++ [
      "gh-fix-ci"
      "quarkus-update"
    ];
  awsExplicitSkills =
    assert builtins.length agentSkillNames == builtins.length (lib.unique agentSkillNames);
    lib.listToAttrs (
      map (
        skill:
        lib.nameValuePair skill.name {
          from = "aws";
          path = lib.removePrefix "${awsSkillsRoot}/" (toString skill.source);
          rename = skill.name;
        }
      ) awsSkillDirectories
    );
in
{
  _file = "home/skills.nix";
  key = "home/skills.nix";
  imports = [ agent-skills-nix.homeManagerModules.default ];

  programs.agent-skills = {
    enable = true;
    sources.aws = {
      path = builtins.toPath "${aws-agent-toolkit}";
      subdir = "skills";
    };
    sources.openai = {
      path = builtins.toPath "${openai-skills}";
      subdir = "skills/.curated";
    };
    sources.quarkus = {
      path = builtins.toPath "${quarkus-skills}";
      subdir = "skills";
    };
    sources.awesome-copilot = {
      path = builtins.toPath "${awesomeCopilotSource}";
      subdir = "skills";
    };
    sources.jbang-agent-skills = {
      path = builtins.toPath "${jbang-agent-skills}";
    };
    sources.softaworks-agent-toolkit = {
      path = builtins.toPath "${softaworks-agent-toolkit}";
      subdir = "skills";
    };
    sources.cloudflare-security-audit-skill = {
      path = builtins.toPath "${cloudflare-security-audit-skill}";
      subdir = "skills";
    };
    sources.caveman = {
      path = builtins.toPath "${caveman}";
      subdir = "skills";
    };
    sources.qmd = {
      path = builtins.toPath "${qmd}";
      subdir = "skills";
    };
    sources.tui-design-skill = {
      path = builtins.toPath "${tui-design-skill}";
      subdir = "skills";
    };
    sources.chrome-devtools-mcp = {
      path = builtins.toPath "${chrome-devtools-mcp}";
      subdir = "skills";
    };
    sources.gh-stack = {
      path = builtins.toPath "${gh-stack}";
      subdir = "skills";
    };
    sources.updatecli-skills = {
      path = builtins.toPath "${updatecli-skills}";
      subdir = "skills";
    };
    skills.enableAll = [ "jbang-agent-skills" ];
    skills.explicit =
      awsExplicitSkills
      // lib.listToAttrs (
        map (
          name:
          lib.nameValuePair name {
            from = "awesome-copilot";
            path = name;
          }
        ) awesomeCopilotSkillNames
      )
      // lib.listToAttrs (
        map (
          name:
          lib.nameValuePair name {
            from = "softaworks-agent-toolkit";
            path = name;
          }
        ) softaworksSkillNames
      )
      // {
        "gh-fix-ci" = {
          from = "openai";
          path = "gh-fix-ci";
        };
        "quarkus-update" = {
          from = "quarkus";
          path = "quarkus-update";
        };
        "security-audit" = {
          from = "cloudflare-security-audit-skill";
          path = "security-audit";
        };
        "caveman" = {
          from = "caveman";
          path = "caveman";
        };
        "investigate-first" = {
          from = "caveman";
          path = "investigate-first";
        };
        "surgical-patch" = {
          from = "caveman";
          path = "surgical-patch";
        };
        "safe-refactor" = {
          from = "caveman";
          path = "safe-refactor";
        };
        "verify-and-stop" = {
          from = "caveman";
          path = "verify-and-stop";
        };
        "tui-design" = {
          from = "tui-design-skill";
          path = "tui-design";
        };
        "qmd" = {
          from = "qmd";
          path = "qmd";
        };
        "chrome-devtools" = {
          from = "chrome-devtools-mcp";
          path = "chrome-devtools";
        };
        "chrome-devtools-cli" = {
          from = "chrome-devtools-mcp";
          path = "chrome-devtools-cli";
        };
        "inspect-in-devtools" = {
          from = "chrome-devtools-mcp";
          path = "inspect-in-devtools";
        };
        "gh-stack" = {
          from = "gh-stack";
          path = "gh-stack";
        };
        "updatecli" = {
          from = "updatecli-skills";
          path = "updatecli";
        };
      };
    targets.agents = {
      enable = true;
      structure = "symlink-tree";
    };
    # Claude Code only reads ${CLAUDE_CONFIG_DIR:-$HOME/.claude}/skills, not ~/.agents/skills.
    targets.claude = {
      enable = true;
      structure = "symlink-tree";
    };
  };
}
