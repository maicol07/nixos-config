{ lib, ... }:
let
  instructions = ../../../AGENTS.md;
  skills = ../../../skills;
in
{
  home.file = {
    ".codex/AGENTS.md".source = instructions;
    ".claude/CLAUDE.md".source = instructions;
    ".gemini/GEMINI.md".source = instructions;
  }
  # Link each skill separately so locally installed skills can coexist.
  # ~/.agents/skills is read by Codex, and by Gemini through a ~/.gemini/config/skills symlink.
  // lib.concatMapAttrs (name: _: {
    ".agents/skills/${name}".source = skills + "/${name}";
    ".claude/skills/${name}".source = skills + "/${name}";
  }) (builtins.readDir skills);
}
