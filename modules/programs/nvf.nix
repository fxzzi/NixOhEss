{
  inputs,
  config,
  lib,
  pkgs,
  hostName,
  ...
}:
let
  inherit (lib) mkEnableOption mkIf mkLuaInline;
  cfg = config.cfg.programs.nvf;
  wallust = config.cfg.programs.wallust.enable;
  flake = ''(builtins.getFlake "${config.programs.nh.flake}")'';
in
{
  options.cfg.programs.nvf.enable = mkEnableOption "Neovim";
  imports = [ inputs.nvf.nixosModules.default ];
  config = mkIf cfg.enable {
    environment.sessionVariables = {
      EDITOR = "nvim";
      MANPAGER = "nvim -n --cmd 'set laststatus=0 nonumber noruler noshowcmd' +Man!";
    };
    xdg.mime.defaultApplications = {
      "text/*" = "org.neovim.nvim.desktop";
    };
    hj.xdg.config.files."wallust/wallust.toml" = mkIf wallust {
      value.templates.nvim = {
        target = "~/.cache/wallust/nvim.lua";
        template = pkgs.writeText "nvim.lua" ''
          return {
            text = "{{foreground}}",
            subtext1 = "{{foreground | darken(0.1)}}",
            subtext0 = "{{foreground | darken(0.2)}}",
            overlay2 = "{{foreground | darken(0.3)}}",
            overlay1 = "{{foreground | darken(0.4)}}",
            overlay0 = "{{foreground | darken(0.5)}}",
            surface2 = "{{background | lighten(0.3)}}",
            surface1 = "{{background | lighten(0.2)}}",
            surface0 = "{{background | lighten(0.1)}}",
            base = "{{background}}",
            mantle = "{{background}}",
            crust = "{{background}}",
            blue = "{{color12}}",
            mauve = "{{color13}}",
          }
        '';
      };
    };
    programs.nvf = {
      enable = true;
      settings = {
        vim = {
          # core
          options = {
            tabstop = 2;
            shiftwidth = 2;
          };
          searchCase = "smart";
          undoFile.enable = true; # multi-session undo
          enableLuaLoader = true;
          clipboard = {
            enable = true;
            providers.wl-copy.enable = true;
            registers = "unnamedplus";
          };
          luaConfigRC.popup-menu = ''
            -- Remove "disable mouse" entries from the context menu
            vim.cmd.aunmenu([[PopUp.How-to\ disable\ mouse]])
            vim.cmd.aunmenu("PopUp.-2-")
          '';
          # reload colours when wallust changes them
          luaConfigRC.wallust = mkIf wallust ''
            local wallust_dir = vim.fn.expand("~/.cache/wallust")
            vim.uv.new_fs_event():start(wallust_dir, {}, function(_, file)
              if file ~= "nvim.lua" then return end
              vim.defer_fn(function()
                local ctp = require("catppuccin")
                ctp.options.color_overrides.mocha = dofile(wallust_dir .. "/nvim.lua")
                ctp.setup(ctp.options)
                vim.cmd.colorscheme("catppuccin")
              end, 100)
            end)
          '';

          # lsp
          lsp = {
            enable = true;
            formatOnSave = true;
            trouble.enable = true;
            servers.nixd.settings.nixd = {
              nixpkgs.expr = "${flake}.nixosConfigurations.${hostName}.pkgs";
              options.nixos.expr = "${flake}.nixosConfigurations.${hostName}.options";
            };
          };

          # languages
          languages = {
            enableFormat = true;
            enableTreesitter = true;
            enableExtraDiagnostics = true;

            bash.enable = true;
            clang.enable = true;
            css.enable = true;
            html.enable = true;
            lua.enable = true;
            markdown = {
              enable = true;
              extensions.render-markdown-nvim = {
                enable = true;
                setupOpts = {
                  html.comment.conceal = false;
                  sign.enabled = false;
                  heading = {
                    width = "block";
                    right_pad = 2;
                  };
                  code = {
                    width = "block";
                    left_pad = 1;
                    right_pad = 2;
                  };
                  win_options = {
                    linebreak = {
                      default = true;
                      rendered = true;
                    };
                    breakindent = {
                      default = true;
                      rendered = true;
                    };
                  };
                };
              };
            };
            nix = {
              enable = true;
              format.type = [ "nixfmt" ];
              lsp.servers = [ "nixd" ];
            };
            python.enable = true;
            toml.enable = true;
            typescript = {
              enable = true;
              format.type = [ "biome" ];
            };
            typst.enable = true;
            yaml.enable = true;
          };

          # completion & editing
          autocomplete.blink-cmp = {
            enable = true;
            setupOpts.signature.enabled = true;
          };
          snippets.luasnip.enable = true;
          autopairs.nvim-autopairs.enable = true;

          # navigation
          telescope.enable = true;
          filetree.neo-tree.enable = true;
          tabline.nvimBufferline.enable = true;
          binds.whichKey.enable = true;

          # git
          git.enable = true;
          terminal.toggleterm = {
            enable = true;
            lazygit.enable = true;
          };

          # looks
          theme = {
            enable = true;
            default = "catppuccin";
            themes.catppuccin = {
              enable = true;
              setupOpts = {
                flavour = "mocha";
                transparent_background = true;
                # not exposed by nvf
                integrations.render_markdown = true;
                # the integration uses mantle, which wallust sets to the background
                custom_highlights = mkLuaInline ''
                  function(c) return { RenderMarkdownCode = { bg = c.surface0 } } end
                '';
                # float.transparent = true;
                color_overrides.mocha = mkIf wallust (mkLuaInline ''
                  (function()
                    local ok, colors = pcall(dofile, vim.fn.expand("~/.cache/wallust/nvim.lua"))
                    return ok and colors or {}
                  end)()
                '');
              };
            };
            catppuccin.integrations = {
              bufferline.enable = true;
              fidget.enable = true;
              gitsigns.enable = true;
              leap.enable = true;
              navic.enable = true;
              noice.enable = true;
              telescope.enable = true;
              which_key.enable = true;
            };
          };
          statusline.lualine = {
            enable = true;
            integrations.breadcrumbs.navbuddy.enable = true;
          };
          visuals = {
            nvim-web-devicons.enable = true;
            fidget-nvim.enable = true;
            highlight-undo.enable = true;
            indent-blankline.enable = true;
          };
          ui = {
            noice.enable = true;
            colorizer = {
              enable = true;
              setupOpts = {
                options.parsers.names.enable = false;
                filetypes = {
                  "*" = { };
                  css.names = true;
                  scss.names = true;
                };
              };
            };
            illuminate.enable = true;
            fastaction.enable = true; # code actions
          };
          notes.todo-comments.enable = true;

          utility = {
            motion.leap.enable = true;
            sleuth.enable = true;
            diffview-nvim.enable = true;
            icon-picker.enable = true;
          };
        };
      };
    };
  };
}
