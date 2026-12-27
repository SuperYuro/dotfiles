# テスト — 旧 after/plugin/test.lua
{ lib, ... }:
let
  inherit (lib.nixvim) mkRaw;
in
{
  plugins.neotest = {
    enable = true;

    adapters = {
      golang = {
        enable = true;
        settings = {
          go_test_args = [
            "-v"
            "-race"
            "-count=1"
          ];
          testify_enabled = false;
          warn_test_name_daps = true;
          warn_test_no_excuted = true;
        };
      };
      dotnet = {
        enable = true;
        settings.discovery_root = "project";
      };
    };
  };

  # mode 未指定だと生成コードが vim.keymap.set("", ...) となり
  # Normal マッピングとして登録されないため明示する
  keymaps = [
    {
      mode = "n";
      key = "<F6>";
      action.__raw = ''
        function()
          require("neotest").run.run(vim.fn.expand("%"))
        end
      '';
      options.desc = "Run test for current file";
    }
    {
      mode = "n";
      key = "<S-F6>";
      action.__raw = ''
        function()
          require("neotest").run.stop()
        end
      '';
      options.desc = "Stop test";
    }
  ];
}
