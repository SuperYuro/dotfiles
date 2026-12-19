# btop — Catppuccin Latte (テーマファイル + 旧 btop.conf の設定)
{
  programs.btop = {
    enable = true;

    settings = {
      color_theme = "catppuccin_latte.theme";
      theme_background = true;
      truecolor = true;

      presets = "cpu:1:default,proc:0:default cpu:0:default,mem:0:default,net:0:default cpu:0:block,net:0:tty";
      rounded_corners = true;
      terminal_sync = true;
      graph_symbol = "braille";

      shown_boxes = "cpu mem net proc";
      update_ms = 100;

      proc_sorting = "cpu lazy";
      proc_colors = true;
      proc_gradient = true;
      proc_mem_bytes = true;
      proc_cpu_graphs = true;

      cpu_graph_upper = "Auto";
      cpu_graph_lower = "Auto";
      cpu_invert_lower = true;
      show_uptime = true;
      show_cpu_watts = true;
      check_temp = true;
      cpu_sensor = "Auto";
      show_coretemp = true;
      temp_scale = "celsius";
      show_cpu_freq = true;
      freq_mode = "first";
      clock_format = "%X";

      mem_graphs = false;
      zfs_arc_cached = true;
      show_swap = true;
      swap_disk = true;
      show_disks = true;
      only_physical = true;
      use_fstab = true;
      show_io_stat = true;

      net_download = 100;
      net_upload = 100;
      net_auto = true;
      net_sync = true;

      show_battery = true;
      selected_battery = "Auto";
      show_battery_watts = true;

      log_level = "WARNING";
      save_config_on_exit = true;
      gpu_mirror_graph = true;
      shown_gpus = "nvidia amd intel apple";
    };
  };

  # Catppuccin Latte テーマ (btop は設定ディレクトリ内の themes/ を参照する)
  xdg.configFile."btop/themes/catppuccin_latte.theme".source = ../files/btop/themes/catppuccin_latte.theme;
}
