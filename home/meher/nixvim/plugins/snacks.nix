{ ... }: {
  plugins.snacks = {
    enable = true;
    settings = {
      # Snacks provides the floating terminal used by code-runner.nvim.
      # Bigfile/notifier/etc are disabled to avoid overlapping with noice/notify.
      bigfile = {
        enabled = false;
      };
      notifier = {
        enabled = false;
      };
      quickfile = {
        enabled = false;
      };
      statuscolumn = {
        enabled = false;
      };
      words = {
        enabled = false;
      };
    };
  };
}
