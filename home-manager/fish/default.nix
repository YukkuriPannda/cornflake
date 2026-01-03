{ ... }:
{
  programs.fish.enable = true;

  xdg.configFile."fish/functions/fish_prompt.fish".source = ./functions/fish_prompt.fish;
}
