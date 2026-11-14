{ ... }: {
  programs.zapfast = {
    enable = true;
    settings = {
      check_for_updates = false;
      message_sound = "none";
    };
  };
}
