# GitHub CLI — 旧 dotfiles-old/config/config/gh/config.yml
{
  programs.gh = {
    enable = true;

    settings = {
      git_protocol = "https";
      prompt = "enabled";
      prefer_editor_prompt = "disabled";
      spinner = "enabled";
      color_labels = "disabled";
      accessible_colors = "disabled";
      accessible_prompter = "disabled";

      aliases.co = "pr checkout";
    };
  };
}
