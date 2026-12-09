{ inputs, ... }: {
  imports = [ inputs.agent-skills.homeManagerModules.default ];
  programs.agent-skills = {
    enable = true;
    sources = {
      anthropic = {
        input = "anthropic-skills";
        subdir = "skills";
        idPrefix = "anthropic";
      };
      superpowers = {
        input = "obra-superpowers";
        subdir = "skills";
        idPrefix = "superpowers";
      };
      last30days = {
        input = "last30days-skill";
        subdir = "skills";
        idPrefix = "last30days";
      };
      ponytail = {
        input = "ponytail";
        subdir = "skills";
        idPrefix = "ponytail";
      };
      hyperdroid = {
        input = "hyperdroid-skill";
        subdir = "skills";
        idPrefix = "hyperdroid";
      };
    };
    skills.enable = [
      # writing/planning/review process
      "superpowers/using-superpowers"
      "superpowers/brainstorming"
      "superpowers/writing-plans"
      "superpowers/executing-plans"
      "superpowers/dispatching-parallel-agents"
      "superpowers/using-git-worktrees"
      "superpowers/finishing-a-development-branch"
      "superpowers/requesting-code-review"
      "superpowers/receiving-code-review"
      # implementation discipline
      "superpowers/test-driven-development"
      "superpowers/systematic-debugging"
      "superpowers/verification-before-completion"
      # lean-mode pair
      "ponytail/ponytail"
      "ponytail/ponytail-review"
      "ponytail/ponytail-audit"
      # skill authoring, UI work, web testing
      "anthropic/skill-creator"
      "anthropic/frontend-design"
      "anthropic/webapp-testing"
      # android (adb + gradle for the capacitor apps)
      "hyperdroid/android"
      "hyperdroid/android-build"
      # /last30days command (apps/opencode, apps/pi)
      "last30days/last30days"
    ];
    targets = {
      agents.enable = true;
      opencode.enable = true;
      pi.enable = true;
    };
  };
}
