math.randomseed(math.floor(globals.realtime * 1000) + globals.framecount);
local pui = require("neverlose/pui");
local base64 = require("neverlose/base64");
local clipboard = require("neverlose/clipboard");
pui.colors.warn = color("#BABD5B");
ffi.cdef("    typedef struct {\n        char pad_0000[20];\n        int m_nOrder;\n        int m_nSequence;\n        float m_flPrevCycle;\n        float m_flWeight;\n        float m_flWeightDeltaRate;\n        float m_flPlaybackRate;\n        float m_flCycle;\n        void* m_pOwner;\n        char pad_0038[4];\n    } CAnimationLayer;\n");
local VERSION_LABELS = {};
for version_number = 1, 81 do
    VERSION_LABELS[version_number] = string.format("V%03d", version_number);
end;
local HITMARKER_LINES = {
    {
        5,
        5,
        10,
        10
    },
    {
        -5,
        5,
        -10,
        10
    },
    {
        -5,
        -5,
        -10,
        -10
    },
    {
        5,
        -5,
        10,
        -10
    }
};
local WATERMARK_FONT_MODES = {
    Pixel = 2,
    Default = 1,
    Bold = 4,
    Console = 3
};
local _, _, WATERMARK_VALUE = color(255, 255, 255, 255):to_hsv();
local app = new_class():struct("references")({
    rage = {
        main = {
            dt = pui.find("Aimbot", "Ragebot", "Main", "Double Tap"), 
            dt_lag = pui.find("Aimbot", "Ragebot", "Main", "Double Tap", "Lag Options"), 
            hs_lag = pui.find("Aimbot", "Ragebot", "Main", "Hide Shots", "Options"), 
            hs = pui.find("Aimbot", "Ragebot", "Main", "Hide Shots")
        }
    }, 
    antiaim = {
        enabled = pui.find("Aimbot", "Anti Aim", "Angles", "Enabled"), 
        angles = {
            pitch = pui.find("Aimbot", "Anti Aim", "Angles", "Pitch"), 
            extract_yaw = {
                yaw = pui.find("Aimbot", "Anti Aim", "Angles", "yaw"), 
                offset = pui.find("Aimbot", "Anti Aim", "Angles", "yaw", "Offset"), 
                base = pui.find("Aimbot", "Anti Aim", "Angles", "yaw", "Base"), 
                snap = pui.find("Aimbot", "Anti Aim", "Angles", "yaw", "Hidden"), 
                avoid_backstab = pui.find("Aimbot", "Anti Aim", "Angles", "yaw", "Avoid Backstab"), 
                roll = pui.find("Aimbot", "Anti Aim", "Angles", "Extended Angles")
            }, 
            extract_modifier = {
                mode = pui.find("Aimbot", "Anti Aim", "Angles", "yaw Modifier"), 
                offset = pui.find("Aimbot", "Anti Aim", "Angles", "yaw Modifier", "Offset")
            }, 
            extract_desync = {
                switch = pui.find("Aimbot", "Anti Aim", "Angles", "Body yaw"), 
                left_limit = pui.find("Aimbot", "Anti Aim", "Angles", "Body yaw", "left Limit"), 
                right_limit = pui.find("Aimbot", "Anti Aim", "Angles", "Body yaw", "Right Limit"), 
                tweaks = pui.find("Aimbot", "Anti Aim", "Angles", "Body yaw", "Options"), 
                inverter = pui.find("Aimbot", "Anti Aim", "Angles", "Body Yaw", "Inverter"), 
                freestanding = pui.find("Aimbot", "Anti Aim", "Angles", "Body Yaw", "Freestanding")
            }, 
            extract_freestanding = {
                switch = pui.find("Aimbot", "Anti Aim", "Angles", "Freestanding"), 
                disable_jitter = pui.find("Aimbot", "Anti Aim", "Angles", "Freestanding", "Disable yaw Modifiers"), 
                body = pui.find("Aimbot", "Anti Aim", "Angles", "Freestanding", "Body Freestanding")
            }
        }, 
        misc = {
            fake_duck = pui.find("Aimbot", "Anti Aim", "Misc", "Fake Duck"), 
            slow_walk = pui.find("Aimbot", "Anti Aim", "Misc", "Slow Walk"), 
            slidewalk_directory = pui.find("Aimbot", "Anti Aim", "Misc", "Leg Movement")
        }
    }, 
    visuals = {
        world = {
            main = {
                zoom_scope = pui.find("Visuals", "World", "Main", "Override Zoom"), 
                scope_overlay = pui.find("Visuals", "World", "Main", "Override Zoom", "Scope Overlay")
            }
        }
    }, 
    misc = {
        main = {
            other = {
                ping_spike = pui.find("Miscellaneous", "Main", "Other", "Fake Latency")
            }
        }
    }
}):struct("localplayer")({
    flags = 0, 
    pre_predict_command = function(self, cmd)
        self.flags = entity.get_local_player().m_fFlags;
        self.is_in_air = cmd.in_jump or bit.band(self.flags, bit.lshift(1, 0)) == 0;
    end, 
    is_in_duck = function(_, player)
        local player_flags = player.m_fFlags;
        return bit.band(player_flags, 4) == 4;
    end, 
    side = function(_)
        return rage.antiaim:inverter();
    end, 
    state = function(self, _)
        local local_player = entity.get_local_player();
        if not local_player or not local_player:is_alive() then
            return;
        else
            local velocity = local_player.m_vecVelocity:length();
            local team_index = local_player.m_iTeamNum == 2 and 1 or 2;
            local state_index = 1;
            if self.is_in_air then
                state_index = self:is_in_duck(local_player) and 7 or 6;
            elseif velocity > 3 then
                state_index = self:is_in_duck(local_player) and 5 or self.references.antiaim.misc.slow_walk:get() and 3 or 2;
            else
                state_index = self:is_in_duck(local_player) and 4 or 1;
            end;
            if self.antiaim.elements.freestanding:get() and self.antiaim.elements.freestanding_allowed:get() and self.references.antiaim.angles.extract_freestanding.switch:get() then
                state_index = 8;
            end;
            if self.antiaim.elements.manual_yaw:get() ~= "Disabled" then
                state_index = 9;
            end;
            return state_index, team_index;
        end;
    end, 
    disabler_state = function(self, _)
        local local_player = entity.get_local_player();
        if not local_player or not local_player:is_alive() then
            return;
        else
            local velocity = local_player.m_vecVelocity:length();
            local state_index = 1;
            if self.is_in_air then
                state_index = self:is_in_duck(local_player) and 7 or 6;
            elseif velocity > 3 then
                state_index = self:is_in_duck(local_player) and 5 or self.references.antiaim.misc.slow_walk:get() and 3 or 2;
            else
                state_index = self:is_in_duck(local_player) and 4 or 1;
            end;
            return state_index;
        end;
    end, 
    init = function(self)
        local function on_createmove(cmd)
            self:pre_predict_command(cmd);
        end;
        events.createmove(on_createmove);
    end
}):struct("home")({
    init = function(self)
        self.groups = {
            main = pui.create("\v\239\138\189", " ", 1), 
            info = pui.create("\v\239\138\189", "Information", 2), 
            discord = pui.create("\v\239\138\189", ""), 
            products = pui.create("\v\239\138\189", "Our Products"), 
            presets = pui.create("\v\239\138\189", "Presets"), 
            watermark = pui.create("\v\239\138\189", "Watermark")
        };
        self.elements = {
            warning = self.groups.main:label("\a[warn]\239\129\177   \rThe script is a work in progress and some features may not work as intended."), 
            about = self.groups.main:list("", "\v\239\128\135       \r" .. common.get_username(), "\v\239\130\133     \rOther"), 
            progress_version_bar = self.groups.info:slider("\v\226\128\162    \a{Small Text}Versions", 1, 81, 1, nil, function(version_index)
                return VERSION_LABELS[version_index];
            end), 
            config_name = self.groups.info:label("\v\226\128\162    \a{Small Text}Config Name: \v" .. common.get_config_name() .. "  \a{Small Text}\238\136\145"), 
            config_author = self.groups.info:label("    \v\226\164\183  \a{Small Text}Author: \a{Small Text}@\v" .. common.get_config_author()), 
            active_scripts = self.groups.info:list("\v\226\128\162    \a{Small Text}Loaded Scripts  \a{Small Text}\239\160\168", common.get_active_scripts()), 
            watermark_gear = self.groups.watermark:label("\v\238\134\149  \rOptions"), 
            watermark_options = {}
        };
        self.elements.preset_buttons = {};
        self.elements.preset_list = self.groups.presets:list("", {});
        self.elements.preset_input = self.groups.presets:input("", "my new p fig!");
        self.elements.preset_buttons.create = self.groups.presets:button("\v\239\153\158", nil, true, "Create\n\n\a{Small Text}Creates a new preset with the name you enter in the input.");
        self.elements.preset_buttons.load = self.groups.presets:button("\v\239\136\133", nil, true, "Load\n\n\a{Small Text}Loads the selected preset.");
        self.elements.preset_buttons.import = self.groups.presets:button("\v\239\149\175", nil, true, "Import\n\n\a{Small Text}Imports settings from the clipboard and immediately saves them to the selected preset \226\128\148 no need to press the save button afterward.");
        self.elements.preset_buttons.export = self.groups.presets:button("\v\239\149\174", nil, true, "Export\n\n\a{Small Text}Exports settings from the selected preset to the clipboard.");
        self.elements.preset_buttons.save = self.groups.presets:button("\a4CAF50FF\239\131\135", nil, true, "Save\n\n\a{Small Text}Saves your current settings into the selected preset.");
        self.elements.preset_buttons.delete = self.groups.presets:button("              \aF44336FF\239\139\173              ", nil, false, "Delete\n\n\a{Small Text}Deletes the selected preset permanently with no way to recover it.");
        local watermark_options_panel = self.elements.watermark_gear:create();
        self.elements.watermark_options = {
            master = watermark_options_panel:slider("Master Gear", 0, 2, 0), 
            pos_x = watermark_options_panel:slider("x", 0, render.screen_size().x, render.screen_size().x / 2), 
            pos_y = watermark_options_panel:slider("y", 0, render.screen_size().y, render.screen_size().y - 20), 
            separator_back = watermark_options_panel:label("\a{Small Text}\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128"), 
            font = watermark_options_panel:combo("\v\226\128\162  \rFont", "Default", "Pixel", "Console", "Bold"), 
            label = watermark_options_panel:input("\v\226\128\162  \rLabel", "Nyanza"), 
            button = watermark_options_panel:button("   \v\238\136\134  \rPrint the Instruction to the Chat    ", function(_)
                print_chat("\004 \002Watermark Commands\001: ");
                print_chat("\004 \015pre=\001 \226\128\148 Set prefix text");
                print_chat("\004 \015m=\001 \226\128\148 Main text");
                print_chat("\004 \015post=\001 \226\128\148 Set postfix text");
                print_chat("\004 \015nb\001 \226\128\148 Remove brackets");
                print_chat("\004 \015np\001 \226\128\148 Disable prefix");
                print_chat("\004 \016Example\001 (\bCopy!\001): pre=L U A m= S E N S E  post= [BETA]");
                print_chat("   ");
                print_chat("\004 \002Icon Commands\001 (\bFontAwesome.com icons\001)\001: ");
                print_chat("\004 \015icon_pre=\001 \226\128\148 Icon before prefix");
                print_chat("\004 \015icon_post=\001 \226\128\148 Icon after postfix");
                print_chat("\004 \016Example\001 (\bCopy!\001): pre=D E S icon_pre=moon-stars m= Y N C post= icon_post=sparkles");
                print_chat("\004 \016Example #2\001 (\bCopy!\001): pre= icon_pre=star m=DESYNC");
                print_chat("   ");
                print_chat("\004 \002Important:\001: ");
                print_chat("\004 \0151.\001 Commands must be in this order: pre > icon_pre > m > post > icon_post");
                print_chat("\004 \0152.\001 You can use just text without commands: NYANZA.MEOW or desync.max");
                print_chat("\004 \0153.\001 Find icons at: fontawesome.com/icons or click the button in Options.");
            end, true), 
            icons_button = watermark_options_panel:button(" \v\239\138\180 \rIcons ", function()
                panorama.SteamOverlayAPI.OpenExternalBrowserURL("https://fontawesome.com/search?ip=classic&s=solid&o=r");
            end, true), 
            reset_button = watermark_options_panel:button(" \aF44336FF\239\128\145 Reset Position ", function()
                self.elements.watermark_options.pos_x:set(render.screen_size().x / 2);
                self.elements.watermark_options.pos_y:set(render.screen_size().y - 20);
                cvar.play:call("ui\\csgo_ui_contract_type1");
            end, true), 
            copy = watermark_options_panel:button("\v\239\131\133", function()
                local watermark_setup = pui.setup({
                    [1] = self.elements.watermark_options
                }, true);
                local encoded_settings = base64.encode(msgpack.pack(watermark_setup:save()));
                clipboard.set(encoded_settings);
                common.add_event("Settings copied to clipboard successfully", "gear");
                cvar.playvol:call("ui\\beepclear", 1);
            end, true), 
            paste = watermark_options_panel:button("\v\239\131\170", function()
                local watermark_setup = pui.setup({
                    [1] = self.elements.watermark_options
                }, true);
                local decoded_settings = base64.decode(clipboard.get());
                watermark_setup:load((msgpack.unpack(decoded_settings)));
                common.add_event("Settings pasted from clipboard successfully", "gear");
                cvar.playvol:call("ui\\beepclear", 1);
            end, true), 
            back_button = watermark_options_panel:button("\v\239\129\162  \a{Small Text}Back", function()
                cvar.play:call("ui\\csgo_ui_contract_type1");
                self.elements.watermark_options.master:set(0);
            end, true), 
            separator_etc = watermark_options_panel:label("\a{Small Text}\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128"), 
            main_accent = watermark_options_panel:color_picker("\v\226\128\162  \rMain Accent", color(255, 255, 255, 255)), 
            prefix_accent = watermark_options_panel:color_picker("    \v\226\164\183  \rPrefix", color(150, 200, 60, 255)), 
            postfix_accent = watermark_options_panel:color_picker("    \v\226\164\183  \rPostfix", color(235, 97, 97, 255)), 
            colors_button = watermark_options_panel:button("\v\239\148\191  \a{Small Text}Colors", function()
                cvar.play:call("ui\\csgo_ui_contract_type1");
                self.elements.watermark_options.master:set(2);
            end, true), 
            gradient_button = watermark_options_panel:button("\v\239\151\131  \a{Small Text}Gradient", function()
                cvar.play:call("ui\\csgo_ui_contract_type1");
                self.elements.watermark_options.master:set(1);
            end, true), 
            gradient_switch = watermark_options_panel:switch("\v\226\128\162  \rRun Animation"), 
            gradient_saturation = watermark_options_panel:slider("    \v\226\164\183  \rSaturation", 0, 10, 5), 
            gradient_rainbow = watermark_options_panel:switch("            \v\226\164\183  \rRainbow"), 
            gradient_hue = watermark_options_panel:slider("    \v\226\164\183  \rHue", 0, 9, 0, nil, function(hue_index)
                return ({
                    [1] = "Red", 
                    [2] = "Orange", 
                    [3] = "Salad", 
                    [4] = "Green", 
                    [5] = "Cyan", 
                    [6] = "Turquoise", 
                    [7] = "Blue", 
                    [8] = "Indigo", 
                    [9] = "Purple", 
                    [10] = "Pink"
                })[hue_index + 1];
            end), 
            gradient_speed = watermark_options_panel:slider("    \v\226\164\183  \rSpeed", 1, 10, 2)
        };
        self.elements.watermark_options.copy:depend({
            [1] = nil, 
            [2] = 0, 
            [1] = self.elements.watermark_options.master
        }):tooltip("Copy\n\n\a{Small Text}Copies all watermark settings, including colors and gradient, to the clipboard.");
        self.elements.watermark_options.paste:depend({
            [1] = nil, 
            [2] = 0, 
            [1] = self.elements.watermark_options.master
        }):tooltip("Paste\n\n\a{Small Text}Pastes watermark settings from the clipboard.");
        self.elements.watermark_options.gradient_switch:depend({
            [1] = nil, 
            [2] = 1, 
            [1] = self.elements.watermark_options.master
        });
        self.elements.watermark_options.gradient_saturation:depend({
            [1] = nil, 
            [2] = 1, 
            [1] = self.elements.watermark_options.master
        }, self.elements.watermark_options.gradient_switch);
        self.elements.watermark_options.gradient_rainbow:depend({
            [1] = nil, 
            [2] = 1, 
            [1] = self.elements.watermark_options.master
        }, {
            [1] = nil, 
            [2] = 1, 
            [3] = 10, 
            [1] = self.elements.watermark_options.gradient_saturation
        }, self.elements.watermark_options.gradient_switch);
        self.elements.watermark_options.gradient_hue:depend({
            [1] = nil, 
            [2] = 1, 
            [1] = self.elements.watermark_options.master
        }, {
            [1] = nil, 
            [2] = 1, 
            [3] = 10, 
            [1] = self.elements.watermark_options.gradient_saturation
        }, {
            [1] = nil, 
            [2] = false, 
            [1] = self.elements.watermark_options.gradient_rainbow
        }, self.elements.watermark_options.gradient_switch);
        self.elements.watermark_options.gradient_speed:depend({
            [1] = nil, 
            [2] = 1, 
            [1] = self.elements.watermark_options.master
        }, self.elements.watermark_options.gradient_switch);
        self.elements.watermark_options.font:depend({
            [1] = nil, 
            [2] = 0, 
            [1] = self.elements.watermark_options.master
        });
        self.elements.watermark_options.master:depend({
            [1] = nil, 
            [2] = 100, 
            [1] = self.elements.progress_version_bar
        });
        self.elements.watermark_options.pos_x:depend({
            [1] = nil, 
            [2] = 100, 
            [1] = self.elements.progress_version_bar
        });
        self.elements.watermark_options.pos_y:depend({
            [1] = nil, 
            [2] = 100, 
            [1] = self.elements.progress_version_bar
        });
        self.elements.watermark_options.separator_back:depend({
            [1] = nil, 
            [2] = 1, 
            [3] = 2, 
            [1] = self.elements.watermark_options.master
        });
        self.elements.watermark_options.back_button:depend({
            [1] = nil, 
            [2] = 1, 
            [3] = 2, 
            [1] = self.elements.watermark_options.master
        });
        self.elements.watermark_options.separator_etc:depend({
            [1] = nil, 
            [2] = 0, 
            [1] = self.elements.watermark_options.master
        });
        self.elements.watermark_options.label:depend({
            [1] = nil, 
            [2] = 0, 
            [1] = self.elements.watermark_options.master
        }):tooltip("Enter a word you want to show as a watermark. You can just type a simple word here.\n\n\a{Small Text}If you want to use icons, prefix, postfix, or get more options, click \"Print the Instruction to the Chat\"");
        self.elements.watermark_options.button:depend({
            [1] = nil, 
            [2] = 0, 
            [1] = self.elements.watermark_options.master
        });
        self.elements.watermark_options.icons_button:depend({
            [1] = nil, 
            [2] = 0, 
            [1] = self.elements.watermark_options.master
        }):tooltip("Opens a website in your browser where you can find icon names for the watermark.");
        self.elements.watermark_options.reset_button:depend({
            [1] = nil, 
            [2] = 0, 
            [1] = self.elements.watermark_options.master
        });
        self.elements.watermark_options.colors_button:depend({
            [1] = nil, 
            [2] = 0, 
            [1] = self.elements.watermark_options.master
        });
        self.elements.watermark_options.gradient_button:depend({
            [1] = nil, 
            [2] = 0, 
            [1] = self.elements.watermark_options.master
        });
        self.elements.watermark_options.main_accent:depend({
            [1] = nil, 
            [2] = 2, 
            [1] = self.elements.watermark_options.master
        });
        self.elements.watermark_options.prefix_accent:depend({
            [1] = nil, 
            [2] = 2, 
            [1] = self.elements.watermark_options.master
        });
        self.elements.watermark_options.postfix_accent:depend({
            [1] = nil, 
            [2] = 2, 
            [1] = self.elements.watermark_options.master
        });
        self.elements.progress_version_bar:depend({
            [1] = nil, 
            [2] = 1, 
            [1] = self.elements.about
        });
        self.elements.config_name:depend({
            [1] = nil, 
            [2] = 1, 
            [1] = self.elements.about
        });
        self.elements.config_author:depend({
            [1] = nil, 
            [2] = 1, 
            [1] = self.elements.about
        });
        self.elements.active_scripts:depend({
            [1] = nil, 
            [2] = 1, 
            [1] = self.elements.about
        });
        self.elements.preset_buttons.save:depend({
            [1] = nil, 
            [2] = 2, 
            [1] = self.elements.about
        });
        self.elements.preset_buttons.load:depend({
            [1] = nil, 
            [2] = 2, 
            [1] = self.elements.about
        });
        self.elements.preset_buttons.export:depend({
            [1] = nil, 
            [2] = 2, 
            [1] = self.elements.about
        });
        self.elements.preset_buttons.import:depend({
            [1] = nil, 
            [2] = 2, 
            [1] = self.elements.about
        });
        self.elements.preset_buttons.delete:depend({
            [1] = nil, 
            [2] = 2, 
            [1] = self.elements.about
        });
        self.elements.preset_buttons.create:depend({
            [1] = nil, 
            [2] = 2, 
            [1] = self.elements.about
        });
        self.elements.preset_list:depend({
            [1] = nil, 
            [2] = 2, 
            [1] = self.elements.about
        });
        self.elements.preset_input:depend({
            [1] = nil, 
            [2] = 2, 
            [1] = self.elements.about
        });
        self.elements.watermark_gear:depend({
            [1] = nil, 
            [2] = 2, 
            [1] = self.elements.about
        });
    end
}):struct("presets")({
    init = function(self)
        self.database = db.snapshot555_555 or {};
        self.system_presets = {
            pui.string("\v\226\128\162  \rSnappy  \v\226\156\166"), 
            pui.string("\v\226\128\162  \rSnapper"), 
            pui.string("\v\226\128\162  \rDefault"), 
            pui.string("\v\226\128\162  \rDelayed  \a{Small Text}(Empty!)"), 
            pui.string("\v\226\128\162  \rAggressive"), 
            pui.string("\a{Small Text}\226\128\162  Test  (Improving soon)")
        };
        self.separator = pui.string("\a{Small Text}\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128");
        if not self.database[pui.string("\v\226\128\162  \rSnappy  \v\226\156\166")] or #self.database == 0 then
            self.database[pui.string("\v\226\128\162  \rSnappy  \v\226\156\166")] = "lIaxd2F0ZXJtYXJrX29wdGlvbnONr2dyYWRpZW50X3N3aXRjaMKlcG9zX3jNA8CuZ3JhZGllbnRfc3BlZWQBsGdyYWRpZW50X3JhaW5ib3fCq21haW5fYWNjZW50qSNGRkZGRkY1RaxncmFkaWVudF9odWUArXByZWZpeF9hY2NlbnSpI0NCQ0JGNkZGrnBvc3RmaXhfYWNjZW50qSNGRkZGRkZGRqRmb250p0RlZmF1bHSzZ3JhZGllbnRfc2F0dXJhdGlvbgClcG9zX3nNBCSlbGFiZWyoc25hcHNob3SmbWFzdGVyAKVhYm91dAKrcHJlc2V0X2xpc3QItHByb2dyZXNzX3ZlcnNpb25fYmFyUK5hY3RpdmVfc2NyaXB0cwGscHJlc2V0X2lucHV0p1NuYXBwZXKLsmRpc2FibGVfbGNfZ3JlbmFkZcOqbWFudWFsX3lhd6hEaXNhYmxlZKdib2R5X2Zzw6lkaXNhYmxlcnORoX6mc3RhdGVzB6V0ZWFtcwGuZm9yY2VfYnJlYWtfbGOZ2SQHe0xpbmsgQWN0aXZlfe+cjCAgICAHREVGQVVMVFJ1bm5pbmfZJQd7TGluayBBY3RpdmV975WUICAgICAHREVGQVVMVFNsb3dpbmfZJQd7TGluayBBY3RpdmV974aTICAgB0RFRkFVTFRDcm91Y2hpbmfZJQd7TGluayBBY3RpdmV97ouOICAgIAdERUZBVUxUU25lYWtpbmfZIAd7TGluayBBY3RpdmV97pWGICAgIAdERUZBVUxUQWly2SgHe0xpbmsgQWN0aXZlfe6VhyAgB0RFRkFVTFRBaXIgQ3JvdWNoaW5n2SgHe0xpbmsgQWN0aXZlfe6TgSAgIAdERUZBVUxURnJlZXN0YW5kaW5n2SIHe0xpbmsgQWN0aXZlfe+BuSAgB0RFRkFVTFRNYW51YWxzoX6sZnJlZXN0YW5kaW5nwqpoaWRlX3Nob3RzqEJyZWFrIExDrW9wdGlvbnNfdGFibGWLr3R3ZWFrc195YXdfdHlwZaRTcGluqGZha2VfbGFnwq1mYWtlX2xhZ190eXBlqUFsd2F5cyBvbqx0d2Vha3NfcmFuZ2XMtKx0d2Vha3Nfc3BlZWQDpnR3ZWFrc5Ghfq5hdm9pZF9iYWNrc3RhYsOydHdlYWtzX2xlZnRfb2Zmc2V04qx0d2Vha3NfcGl0Y2iiVXCzdHdlYWtzX3JpZ2h0X29mZnNldB6pc2FmZV9oZWFklNkmB3tMaW5rIEFjdGl2ZX3vhoMgICAgIAdERUZBVUxUU3RhbmRpbmfZWgd7TGluayBBY3RpdmV974aTICAgB0RFRkFVTFRDcm91Y2hpbmcgIAd7U21hbGwgVGV4dH0rICAHe0xpbmsgQWN0aXZlfe6LjiAgB0RFRkFVTFRTbmVha2luZ9lNB3tMaW5rIEFjdGl2ZX3ulYcgIAdERUZBVUxUQWlyIENyb3VjaGluZyAgB3tTbWFsbCBUZXh0fSsgIAdERUZBVUxUS25pZmUvVGFzZXKhfrRmcmVlc3RhbmRpbmdfYWxsb3dlZMOZkt4AJ6xib2R5X29wdGlvbnOPqmxpbWl0X3R5cGWlVGlja3OxdHlwZV9yYW5kb21fdmFsdWUEqGludmVydGVywqlsaW1pdF9taW46qmxlZnRfbGltaXQ8pmppdHRlcsOrcmlnaHRfbGltaXQ8rGxpbWl0X3RpbWluZwGsZnJlZXN0YW5kaW5nqERpc2FibGVkrGxpbWl0X3RpY2tfbDqkdHlwZaZTdGF0aWOsbGltaXRfdGlja19yOrB0eXBlX3RpY2tzX3ZhbHVlBKlsaW1pdF9tYXg6pm1hc3RlcgCodGlja2Jhc2WpTmV2ZXJsb3Nlp2RlbGF5XzEBp2RlbGF5XzIUpGJvZHnDp2RlbGF5XzQCp2RlbGF5XzUCp2RlbGF5XzYCp2RlbGF5XzcCrnRpY2tiYXNlX2Nob2tlELJ0aWNrYmFzZV9ybmRtX3R5cGWnRGVmYXVsdKptb2RpZmllcl8xAK10aWNrYmFzZV9ybmRtD690aWNrYmFzZV9ybmRtXzIQqm1vZGlmaWVyXzIAqnRpY2tiYXNlXzEPrnlhd19vcHRpb25zX2V4haVkZWxhecKsb2Zmc2V0X3JpZ2h0IatvZmZzZXRfbGVmdOWtZGVsYXlfc2xpZGVycwGmbWFzdGVyAKp0aWNrYmFzZV8zEKptb2RpZmllcl80AKp0aWNrYmFzZV80EKp5YXdfb2Zmc2V0AKp0aWNrYmFzZV81EKhtb2RpZmllcqZPZmZzZXSqdGlja2Jhc2VfNhCqbW9kaWZpZXJfNgCnZGVsYXlfMwKqdGlja2Jhc2VfNxCvbW9kaWZpZXJfb2Zmc2V0/6dkZWxheV84Aqptb2RpZmllcl83ALBtb2RpZmllcl9vcHRpb25zgqlyYW5kb21pemXCp3NsaWRlcnMDqm1vZGlmaWVyXzMAsHRpY2tiYXNlX3NsaWRlcnMDqm1vZGlmaWVyXzUAqm1vZGlmaWVyXzgAqHlhd19tb2RlAqp0aWNrYmFzZV8yELJ0aWNrYmFzZV9yYW5kb21pemXDqnRpY2tiYXNlXzgP3gAnrGJvZHlfb3B0aW9uc4+qbGltaXRfdHlwZaVUaWNrc7F0eXBlX3JhbmRvbV92YWx1ZQSoaW52ZXJ0ZXLCqWxpbWl0X21pbjqqbGVmdF9saW1pdDymaml0dGVyw6tyaWdodF9saW1pdDysbGltaXRfdGltaW5nAaxmcmVlc3RhbmRpbmeoRGlzYWJsZWSsbGltaXRfdGlja19sJqR0eXBlplN0YXRpY6xsaW1pdF90aWNrX3I6sHR5cGVfdGlja3NfdmFsdWUEqWxpbWl0X21heDqmbWFzdGVyAah0aWNrYmFzZalOZXZlcmxvc2WnZGVsYXlfMQGnZGVsYXlfMhSkYm9kecOnZGVsYXlfNAKnZGVsYXlfNQKnZGVsYXlfNgKnZGVsYXlfNwKudGlja2Jhc2VfY2hva2UQsnRpY2tiYXNlX3JuZG1fdHlwZadEZWZhdWx0qm1vZGlmaWVyXzEArXRpY2tiYXNlX3JuZG0Pr3RpY2tiYXNlX3JuZG1fMhCqbW9kaWZpZXJfMgCqdGlja2Jhc2VfMQ+ueWF3X29wdGlvbnNfZXiFpWRlbGF5wqxvZmZzZXRfcmlnaHQhq29mZnNldF9sZWZ05a1kZWxheV9zbGlkZXJzAaZtYXN0ZXIAqnRpY2tiYXNlXzMPqm1vZGlmaWVyXzQAqnRpY2tiYXNlXzQPqnlhd19vZmZzZXQAqnRpY2tiYXNlXzUPqG1vZGlmaWVypk9mZnNldKp0aWNrYmFzZV82D6ptb2RpZmllcl82AKdkZWxheV8zAqp0aWNrYmFzZV83EK9tb2RpZmllcl9vZmZzZXT/p2RlbGF5XzgCqm1vZGlmaWVyXzcAsG1vZGlmaWVyX29wdGlvbnOCqXJhbmRvbWl6ZcKnc2xpZGVycwOqbW9kaWZpZXJfMwCwdGlja2Jhc2Vfc2xpZGVycwOqbW9kaWZpZXJfNQCqbW9kaWZpZXJfOACoeWF3X21vZGUCqnRpY2tiYXNlXzIQsnRpY2tiYXNlX3JhbmRvbWl6ZcOqdGlja2Jhc2VfOBCS3gAnrGJvZHlfb3B0aW9uc4+qbGltaXRfdHlwZaVUaWNrc7F0eXBlX3JhbmRvbV92YWx1ZQSoaW52ZXJ0ZXLCqWxpbWl0X21pbhyqbGVmdF9saW1pdDqmaml0dGVyw6tyaWdodF9saW1pdDqsbGltaXRfdGltaW5nAqxmcmVlc3RhbmRpbmeoRGlzYWJsZWSsbGltaXRfdGlja19sOqR0eXBlplN0YXRpY6xsaW1pdF90aWNrX3I6sHR5cGVfdGlja3NfdmFsdWUEqWxpbWl0X21heDqmbWFzdGVyAah0aWNrYmFzZalOZXZlcmxvc2WnZGVsYXlfMQKnZGVsYXlfMgSkYm9kecOnZGVsYXlfNAKnZGVsYXlfNQKnZGVsYXlfNgKnZGVsYXlfNwKudGlja2Jhc2VfY2hva2UQsnRpY2tiYXNlX3JuZG1fdHlwZadEZWZhdWx0qm1vZGlmaWVyXzH/rXRpY2tiYXNlX3JuZG0Pr3RpY2tiYXNlX3JuZG1fMhCqbW9kaWZpZXJfMv2qdGlja2Jhc2VfMQ+ueWF3X29wdGlvbnNfZXiFpWRlbGF5wqxvZmZzZXRfcmlnaHQmq29mZnNldF9sZWZ04K1kZWxheV9zbGlkZXJzAaZtYXN0ZXIBqnRpY2tiYXNlXzMQqm1vZGlmaWVyXzQAqnRpY2tiYXNlXzQQqnlhd19vZmZzZXQAqnRpY2tiYXNlXzUQqG1vZGlmaWVypTMtV2F5qnRpY2tiYXNlXzYPqm1vZGlmaWVyXzYAp2RlbGF5XzMBqnRpY2tiYXNlXzcPr21vZGlmaWVyX29mZnNldAqnZGVsYXlfOAKqbW9kaWZpZXJfNwCwbW9kaWZpZXJfb3B0aW9uc4KpcmFuZG9taXplwqdzbGlkZXJzBaptb2RpZmllcl8zALB0aWNrYmFzZV9zbGlkZXJzA6ptb2RpZmllcl81AKptb2RpZmllcl84AKh5YXdfbW9kZQKqdGlja2Jhc2VfMhCydGlja2Jhc2VfcmFuZG9taXplw6p0aWNrYmFzZV84EN4AJ6xib2R5X29wdGlvbnOPqmxpbWl0X3R5cGWlVGlja3OxdHlwZV9yYW5kb21fdmFsdWUEqGludmVydGVywqlsaW1pdF9taW4cqmxlZnRfbGltaXQ6pmppdHRlcsOrcmlnaHRfbGltaXQ6rGxpbWl0X3RpbWluZwKsZnJlZXN0YW5kaW5nqERpc2FibGVkrGxpbWl0X3RpY2tfbBykdHlwZaZTdGF0aWOsbGltaXRfdGlja19yOrB0eXBlX3RpY2tzX3ZhbHVlBKlsaW1pdF9tYXg6pm1hc3RlcgGodGlja2Jhc2WpTmV2ZXJsb3Nlp2RlbGF5XzECp2RlbGF5XzIEpGJvZHnDp2RlbGF5XzQCp2RlbGF5XzUCp2RlbGF5XzYCp2RlbGF5XzcCrnRpY2tiYXNlX2Nob2tlELJ0aWNrYmFzZV9ybmRtX3R5cGWnRGVmYXVsdKptb2RpZmllcl8x/610aWNrYmFzZV9ybmRtD690aWNrYmFzZV9ybmRtXzIQqm1vZGlmaWVyXzL9qnRpY2tiYXNlXzEPrnlhd19vcHRpb25zX2V4haVkZWxhecKsb2Zmc2V0X3JpZ2h0JqtvZmZzZXRfbGVmdOCtZGVsYXlfc2xpZGVycwGmbWFzdGVyAap0aWNrYmFzZV8zEKptb2RpZmllcl80AKp0aWNrYmFzZV80D6p5YXdfb2Zmc2V0AKp0aWNrYmFzZV81EKhtb2RpZmllcqhEaXNhYmxlZKp0aWNrYmFzZV82EKptb2RpZmllcl82AKdkZWxheV8zAap0aWNrYmFzZV83EK9tb2RpZmllcl9vZmZzZXQBp2RlbGF5XzgCqm1vZGlmaWVyXzcAsG1vZGlmaWVyX29wdGlvbnOCqXJhbmRvbWl6ZcKnc2xpZGVycwWqbW9kaWZpZXJfMwCwdGlja2Jhc2Vfc2xpZGVycwOqbW9kaWZpZXJfNQCqbW9kaWZpZXJfOACoeWF3X21vZGUCqnRpY2tiYXNlXzIQsnRpY2tiYXNlX3JhbmRvbWl6ZcOqdGlja2Jhc2VfOA+S3gAnrGJvZHlfb3B0aW9uc4+qbGltaXRfdHlwZaVUaWNrc7F0eXBlX3JhbmRvbV92YWx1ZQaoaW52ZXJ0ZXLCqWxpbWl0X21pbjqqbGVmdF9saW1pdDqmaml0dGVyw6tyaWdodF9saW1pdDqsbGltaXRfdGltaW5nCaxmcmVlc3RhbmRpbmeoRGlzYWJsZWSsbGltaXRfdGlja19sOqR0eXBlpVRpY2tzrGxpbWl0X3RpY2tfcjqwdHlwZV90aWNrc192YWx1ZQapbGltaXRfbWF4OqZtYXN0ZXIAqHRpY2tiYXNlpk55YW56YadkZWxheV8xD6dkZWxheV8yFKRib2R5w6dkZWxheV80AqdkZWxheV81AqdkZWxheV82AqdkZWxheV83Aq50aWNrYmFzZV9jaG9rZRCydGlja2Jhc2Vfcm5kbV90eXBlpFdheXOqbW9kaWZpZXJfMQKtdGlja2Jhc2Vfcm5kbQ+vdGlja2Jhc2Vfcm5kbV8yEKptb2RpZmllcl8yG6p0aWNrYmFzZV8xC655YXdfb3B0aW9uc19leIWlZGVsYXnDrG9mZnNldF9yaWdodCyrb2Zmc2V0X2xlZnTQ2q1kZWxheV9zbGlkZXJzAaZtYXN0ZXIBqnRpY2tiYXNlXzMSqm1vZGlmaWVyXzQAqnRpY2tiYXNlXzQCqnlhd19vZmZzZXQAqnRpY2tiYXNlXzUJqG1vZGlmaWVypTMtV2F5qnRpY2tiYXNlXzYQqm1vZGlmaWVyXzYAp2RlbGF5XzMCqnRpY2tiYXNlXzcGr21vZGlmaWVyX29mZnNldAGnZGVsYXlfOAKqbW9kaWZpZXJfNwCwbW9kaWZpZXJfb3B0aW9uc4KpcmFuZG9taXplw6dzbGlkZXJzAqptb2RpZmllcl8zALB0aWNrYmFzZV9zbGlkZXJzCKptb2RpZmllcl81AKptb2RpZmllcl84AKh5YXdfbW9kZQKqdGlja2Jhc2VfMg+ydGlja2Jhc2VfcmFuZG9taXplw6p0aWNrYmFzZV84C94AJ6xib2R5X29wdGlvbnOPqmxpbWl0X3R5cGWlVGlja3OxdHlwZV9yYW5kb21fdmFsdWUGqGludmVydGVywqlsaW1pdF9taW46qmxlZnRfbGltaXQ6pmppdHRlcsOrcmlnaHRfbGltaXQ6rGxpbWl0X3RpbWluZwmsZnJlZXN0YW5kaW5nqERpc2FibGVkrGxpbWl0X3RpY2tfbDqkdHlwZaVUaWNrc6xsaW1pdF90aWNrX3I6sHR5cGVfdGlja3NfdmFsdWUGqWxpbWl0X21heDqmbWFzdGVyAKh0aWNrYmFzZalOZXZlcmxvc2WnZGVsYXlfMQ+nZGVsYXlfMhSkYm9kecOnZGVsYXlfNAKnZGVsYXlfNQKnZGVsYXlfNgKnZGVsYXlfNwKudGlja2Jhc2VfY2hva2UQsnRpY2tiYXNlX3JuZG1fdHlwZadEZWZhdWx0qm1vZGlmaWVyXzECrXRpY2tiYXNlX3JuZG0Pr3RpY2tiYXNlX3JuZG1fMhCqbW9kaWZpZXJfMhuqdGlja2Jhc2VfMQ+ueWF3X29wdGlvbnNfZXiFpWRlbGF5w6xvZmZzZXRfcmlnaHQsq29mZnNldF9sZWZ00NqtZGVsYXlfc2xpZGVycwGmbWFzdGVyAap0aWNrYmFzZV8zEKptb2RpZmllcl80AKp0aWNrYmFzZV80D6p5YXdfb2Zmc2V0AKp0aWNrYmFzZV81D6htb2RpZmllcqUzLVdheap0aWNrYmFzZV82D6ptb2RpZmllcl82AKdkZWxheV8zAqp0aWNrYmFzZV83D69tb2RpZmllcl9vZmZzZXQBp2RlbGF5XzgCqm1vZGlmaWVyXzcAsG1vZGlmaWVyX29wdGlvbnOCqXJhbmRvbWl6ZcOnc2xpZGVycwKqbW9kaWZpZXJfMwCwdGlja2Jhc2Vfc2xpZGVycwOqbW9kaWZpZXJfNQCqbW9kaWZpZXJfOACoeWF3X21vZGUCqnRpY2tiYXNlXzIQsnRpY2tiYXNlX3JhbmRvbWl6ZcOqdGlja2Jhc2VfOBCS3gAnrGJvZHlfb3B0aW9uc4+qbGltaXRfdHlwZaVUaWNrc7F0eXBlX3JhbmRvbV92YWx1ZRCoaW52ZXJ0ZXLCqWxpbWl0X21pbjCqbGVmdF9saW1pdDumaml0dGVyw6tyaWdodF9saW1pdDusbGltaXRfdGltaW5nA6xmcmVlc3RhbmRpbmeoRGlzYWJsZWSsbGltaXRfdGlja19sOqR0eXBlplN0YXRpY6xsaW1pdF90aWNrX3I6sHR5cGVfdGlja3NfdmFsdWUQqWxpbWl0X21heDqmbWFzdGVyAah0aWNrYmFzZaZOeWFuemGnZGVsYXlfMQmnZGVsYXlfMgqkYm9kecOnZGVsYXlfNA6nZGVsYXlfNRSnZGVsYXlfNgynZGVsYXlfNwKudGlja2Jhc2VfY2hva2UQsnRpY2tiYXNlX3JuZG1fdHlwZaRXYXlzqm1vZGlmaWVyXzHQzq10aWNrYmFzZV9ybmRtAq90aWNrYmFzZV9ybmRtXzIWqm1vZGlmaWVyXzLqqnRpY2tiYXNlXzEDrnlhd19vcHRpb25zX2V4haVkZWxhecOsb2Zmc2V0X3JpZ2h0JKtvZmZzZXRfbGVmdOatZGVsYXlfc2xpZGVycwambWFzdGVyAap0aWNrYmFzZV8zD6ptb2RpZmllcl805Kp0aWNrYmFzZV80Aqp5YXdfb2Zmc2V0AKp0aWNrYmFzZV81BKhtb2RpZmllcqU1LVdheap0aWNrYmFzZV82B6ptb2RpZmllcl82EKdkZWxheV8zEap0aWNrYmFzZV83CK9tb2RpZmllcl9vZmZzZXQKp2RlbGF5XzgCqm1vZGlmaWVyXzcssG1vZGlmaWVyX29wdGlvbnOCqXJhbmRvbWl6ZcKnc2xpZGVycwKqbW9kaWZpZXJfM+ywdGlja2Jhc2Vfc2xpZGVycwaqbW9kaWZpZXJfNfyqbW9kaWZpZXJfOOqoeWF3X21vZGUCqnRpY2tiYXNlXzICsnRpY2tiYXNlX3JhbmRvbWl6ZcOqdGlja2Jhc2VfOAfeACesYm9keV9vcHRpb25zj6psaW1pdF90eXBlpVRpY2tzsXR5cGVfcmFuZG9tX3ZhbHVlEKhpbnZlcnRlcsKpbGltaXRfbWluMKpsZWZ0X2xpbWl0O6ZqaXR0ZXLDq3JpZ2h0X2xpbWl0O6xsaW1pdF90aW1pbmcDrGZyZWVzdGFuZGluZ6hEaXNhYmxlZKxsaW1pdF90aWNrX2wcpHR5cGWmU3RhdGljrGxpbWl0X3RpY2tfcjqwdHlwZV90aWNrc192YWx1ZRCpbGltaXRfbWF4OqZtYXN0ZXIBqHRpY2tiYXNlpk55YW56YadkZWxheV8xBadkZWxheV8yCqRib2R5w6dkZWxheV80DqdkZWxheV81CqdkZWxheV82DKdkZWxheV83Aq50aWNrYmFzZV9jaG9rZRCydGlja2Jhc2Vfcm5kbV90eXBlpFdheXOqbW9kaWZpZXJfMdDOrXRpY2tiYXNlX3JuZG0Cr3RpY2tiYXNlX3JuZG1fMhaqbW9kaWZpZXJfMuqqdGlja2Jhc2VfMQOueWF3X29wdGlvbnNfZXiFpWRlbGF5w6xvZmZzZXRfcmlnaHQrq29mZnNldF9sZWZ04q1kZWxheV9zbGlkZXJzBqZtYXN0ZXIAqnRpY2tiYXNlXzMPqm1vZGlmaWVyXzTkqnRpY2tiYXNlXzQCqnlhd19vZmZzZXQAqnRpY2tiYXNlXzUEqG1vZGlmaWVypTUtV2F5qnRpY2tiYXNlXzYHqm1vZGlmaWVyXzYQp2RlbGF5XzMIqnRpY2tiYXNlXzcPr21vZGlmaWVyX29mZnNldAqnZGVsYXlfOAKqbW9kaWZpZXJfNyywbW9kaWZpZXJfb3B0aW9uc4KpcmFuZG9taXplwqdzbGlkZXJzAqptb2RpZmllcl8z7LB0aWNrYmFzZV9zbGlkZXJzBqptb2RpZmllcl81/Kptb2RpZmllcl846qh5YXdfbW9kZQKqdGlja2Jhc2VfMgKydGlja2Jhc2VfcmFuZG9taXplw6p0aWNrYmFzZV84D5LeACesYm9keV9vcHRpb25zj6psaW1pdF90eXBlpVRpY2tzsXR5cGVfcmFuZG9tX3ZhbHVlEKhpbnZlcnRlcsKpbGltaXRfbWluOqpsZWZ0X2xpbWl0O6ZqaXR0ZXLDq3JpZ2h0X2xpbWl0O6xsaW1pdF90aW1pbmcDrGZyZWVzdGFuZGluZ6hEaXNhYmxlZKxsaW1pdF90aWNrX2w6pHR5cGWmU3RhdGljrGxpbWl0X3RpY2tfcjqwdHlwZV90aWNrc192YWx1ZRCpbGltaXRfbWF4OqZtYXN0ZXIBqHRpY2tiYXNlpk55YW56YadkZWxheV8xBqdkZWxheV8yA6Rib2R5w6dkZWxheV80CKdkZWxheV81DadkZWxheV82E6dkZWxheV83Aq50aWNrYmFzZV9jaG9rZRCydGlja2Jhc2Vfcm5kbV90eXBlpFdheXOqbW9kaWZpZXJfMfutdGlja2Jhc2Vfcm5kbQKvdGlja2Jhc2Vfcm5kbV8yFqptb2RpZmllcl8yBap0aWNrYmFzZV8xD655YXdfb3B0aW9uc19leIWlZGVsYXnDrG9mZnNldF9yaWdodCOrb2Zmc2V0X2xlZnTqrWRlbGF5X3NsaWRlcnMBpm1hc3RlcgCqdGlja2Jhc2VfMwKqbW9kaWZpZXJfNP+qdGlja2Jhc2VfNASqeWF3X29mZnNldACqdGlja2Jhc2VfNQ6obW9kaWZpZXKkU3Bpbqp0aWNrYmFzZV82D6ptb2RpZmllcl82+adkZWxheV8zAap0aWNrYmFzZV83Da9tb2RpZmllcl9vZmZzZXQFp2RlbGF5XzgCqm1vZGlmaWVyXzcAsG1vZGlmaWVyX29wdGlvbnOCqXJhbmRvbWl6ZcKnc2xpZGVycwKqbW9kaWZpZXJfM/6wdGlja2Jhc2Vfc2xpZGVycwaqbW9kaWZpZXJfNQKqbW9kaWZpZXJfOACoeWF3X21vZGUCqnRpY2tiYXNlXzICsnRpY2tiYXNlX3JhbmRvbWl6ZcOqdGlja2Jhc2VfOAreACesYm9keV9vcHRpb25zj6psaW1pdF90eXBlpVRpY2tzsXR5cGVfcmFuZG9tX3ZhbHVlEKhpbnZlcnRlcsKpbGltaXRfbWluOqpsZWZ0X2xpbWl0O6ZqaXR0ZXLDq3JpZ2h0X2xpbWl0O6xsaW1pdF90aW1pbmcDrGZyZWVzdGFuZGluZ6hEaXNhYmxlZKxsaW1pdF90aWNrX2wcpHR5cGWmU3RhdGljrGxpbWl0X3RpY2tfcjqwdHlwZV90aWNrc192YWx1ZRCpbGltaXRfbWF4OqZtYXN0ZXIBqHRpY2tiYXNlpk55YW56YadkZWxheV8xBqdkZWxheV8yA6Rib2R5w6dkZWxheV80CKdkZWxheV81DadkZWxheV82E6dkZWxheV83Aq50aWNrYmFzZV9jaG9rZRCydGlja2Jhc2Vfcm5kbV90eXBlpFdheXOqbW9kaWZpZXJfMfutdGlja2Jhc2Vfcm5kbQKvdGlja2Jhc2Vfcm5kbV8yFqptb2RpZmllcl8yBap0aWNrYmFzZV8xD655YXdfb3B0aW9uc19leIWlZGVsYXnDrG9mZnNldF9yaWdodCOrb2Zmc2V0X2xlZnT1rWRlbGF5X3NsaWRlcnMBpm1hc3RlcgCqdGlja2Jhc2VfMwKqbW9kaWZpZXJfNP+qdGlja2Jhc2VfNASqeWF3X29mZnNldACqdGlja2Jhc2VfNQ6obW9kaWZpZXKkU3Bpbqp0aWNrYmFzZV82C6ptb2RpZmllcl82+adkZWxheV8zAap0aWNrYmFzZV83A69tb2RpZmllcl9vZmZzZXQFp2RlbGF5XzgCqm1vZGlmaWVyXzcAsG1vZGlmaWVyX29wdGlvbnOCqXJhbmRvbWl6ZcKnc2xpZGVycwKqbW9kaWZpZXJfM/6wdGlja2Jhc2Vfc2xpZGVycweqbW9kaWZpZXJfNQKqbW9kaWZpZXJfOACoeWF3X21vZGUCqnRpY2tiYXNlXzICsnRpY2tiYXNlX3JhbmRvbWl6ZcOqdGlja2Jhc2VfOA+S3gAnrGJvZHlfb3B0aW9uc4+qbGltaXRfdHlwZaVUaWNrc7F0eXBlX3JhbmRvbV92YWx1ZQSoaW52ZXJ0ZXLCqWxpbWl0X21pbhyqbGVmdF9saW1pdDymaml0dGVyw6tyaWdodF9saW1pdDysbGltaXRfdGltaW5nCKxmcmVlc3RhbmRpbmeoRGlzYWJsZWSsbGltaXRfdGlja19sOqR0eXBlplN0YXRpY6xsaW1pdF90aWNrX3I6sHR5cGVfdGlja3NfdmFsdWUEqWxpbWl0X21heDqmbWFzdGVyAah0aWNrYmFzZaZOeWFuemGnZGVsYXlfMQSnZGVsYXlfMgWkYm9kecOnZGVsYXlfNA2nZGVsYXlfNQinZGVsYXlfNginZGVsYXlfNwSudGlja2Jhc2VfY2hva2UQsnRpY2tiYXNlX3JuZG1fdHlwZadEZWZhdWx0qm1vZGlmaWVyXzEArXRpY2tiYXNlX3JuZG0Cr3RpY2tiYXNlX3JuZG1fMhaqbW9kaWZpZXJfMgaqdGlja2Jhc2VfMQ+ueWF3X29wdGlvbnNfZXiFpWRlbGF5wqxvZmZzZXRfcmlnaHQbq29mZnNldF9sZWZ0561kZWxheV9zbGlkZXJzAqZtYXN0ZXIAqnRpY2tiYXNlXzMCqm1vZGlmaWVyXzQAqnRpY2tiYXNlXzQDqnlhd19vZmZzZXQAqnRpY2tiYXNlXzUFqG1vZGlmaWVypTMtV2F5qnRpY2tiYXNlXzYOqm1vZGlmaWVyXzYAp2RlbGF5XzMOqnRpY2tiYXNlXzcFr21vZGlmaWVyX29mZnNldAqnZGVsYXlfOBGqbW9kaWZpZXJfNwCwbW9kaWZpZXJfb3B0aW9uc4KpcmFuZG9taXplwqdzbGlkZXJzAqptb2RpZmllcl8zALB0aWNrYmFzZV9zbGlkZXJzBqptb2RpZmllcl81AKptb2RpZmllcl84AKh5YXdfbW9kZQKqdGlja2Jhc2VfMgeydGlja2Jhc2VfcmFuZG9taXplw6p0aWNrYmFzZV84At4AJ6xib2R5X29wdGlvbnOPqmxpbWl0X3R5cGWlVGlja3OxdHlwZV9yYW5kb21fdmFsdWUQqGludmVydGVywqlsaW1pdF9taW4cqmxlZnRfbGltaXQ8pmppdHRlcsOrcmlnaHRfbGltaXQ8rGxpbWl0X3RpbWluZw6sZnJlZXN0YW5kaW5np0RlZmF1bHSsbGltaXRfdGlja19sHKR0eXBlplN0YXRpY6xsaW1pdF90aWNrX3I6sHR5cGVfdGlja3NfdmFsdWUQqWxpbWl0X21heDqmbWFzdGVyAah0aWNrYmFzZalOZXZlcmxvc2WnZGVsYXlfMQKnZGVsYXlfMhSkYm9kecOnZGVsYXlfNAOnZGVsYXlfNQqnZGVsYXlfNgWnZGVsYXlfNwKudGlja2Jhc2VfY2hva2UQsnRpY2tiYXNlX3JuZG1fdHlwZadEZWZhdWx0qm1vZGlmaWVyXzEArXRpY2tiYXNlX3JuZG0Cr3RpY2tiYXNlX3JuZG1fMhaqbW9kaWZpZXJfMgCqdGlja2Jhc2VfMQKueWF3X29wdGlvbnNfZXiFpWRlbGF5w6xvZmZzZXRfcmlnaHQAq29mZnNldF9sZWZ0AK1kZWxheV9zbGlkZXJzAaZtYXN0ZXIBqnRpY2tiYXNlXzMPqm1vZGlmaWVyXzQAqnRpY2tiYXNlXzQQqnlhd19vZmZzZXQAqnRpY2tiYXNlXzUQqG1vZGlmaWVyqERpc2FibGVkqnRpY2tiYXNlXzYPqm1vZGlmaWVyXzYAp2RlbGF5XzMCqnRpY2tiYXNlXzcQr21vZGlmaWVyX29mZnNldP+nZGVsYXlfOAKqbW9kaWZpZXJfNwCwbW9kaWZpZXJfb3B0aW9uc4KpcmFuZG9taXplwqdzbGlkZXJzA6ptb2RpZmllcl8zALB0aWNrYmFzZV9zbGlkZXJzA6ptb2RpZmllcl81AKptb2RpZmllcl84AKh5YXdfbW9kZQGqdGlja2Jhc2VfMhaydGlja2Jhc2VfcmFuZG9taXplw6p0aWNrYmFzZV84D5LeACesYm9keV9vcHRpb25zj6psaW1pdF90eXBlpVRpY2tzsXR5cGVfcmFuZG9tX3ZhbHVlBKhpbnZlcnRlcsKpbGltaXRfbWluOqpsZWZ0X2xpbWl0PKZqaXR0ZXLDq3JpZ2h0X2xpbWl0PKxsaW1pdF90aW1pbmcOrGZyZWVzdGFuZGluZ6hEaXNhYmxlZKxsaW1pdF90aWNrX2wcpHR5cGWmU3RhdGljrGxpbWl0X3RpY2tfcjqwdHlwZV90aWNrc192YWx1ZQSpbGltaXRfbWF4OqZtYXN0ZXIBqHRpY2tiYXNlpk55YW56YadkZWxheV8xBqdkZWxheV8yDKRib2R5w6dkZWxheV80AadkZWxheV81BadkZWxheV82A6dkZWxheV83Aq50aWNrYmFzZV9jaG9rZRCydGlja2Jhc2Vfcm5kbV90eXBlp0RlZmF1bHSqbW9kaWZpZXJfMf6tdGlja2Jhc2Vfcm5kbQKvdGlja2Jhc2Vfcm5kbV8yFqptb2RpZmllcl8yBap0aWNrYmFzZV8xBK55YXdfb3B0aW9uc19leIWlZGVsYXnDrG9mZnNldF9yaWdodDGrb2Zmc2V0X2xlZnTqrWRlbGF5X3NsaWRlcnMCpm1hc3RlcgGqdGlja2Jhc2VfMwaqbW9kaWZpZXJfNACqdGlja2Jhc2VfNAKqeWF3X29mZnNldACqdGlja2Jhc2VfNQyobW9kaWZpZXKlNS1XYXmqdGlja2Jhc2VfNgeqbW9kaWZpZXJfNgCnZGVsYXlfMxSqdGlja2Jhc2VfNwKvbW9kaWZpZXJfb2Zmc2V0+qdkZWxheV84Aqptb2RpZmllcl83ALBtb2RpZmllcl9vcHRpb25zgqlyYW5kb21pemXCp3NsaWRlcnMDqm1vZGlmaWVyXzMAsHRpY2tiYXNlX3NsaWRlcnMIqm1vZGlmaWVyXzUAqm1vZGlmaWVyXzgAqHlhd19tb2RlAqp0aWNrYmFzZV8yCbJ0aWNrYmFzZV9yYW5kb21pemXDqnRpY2tiYXNlXzgJ3gAnrGJvZHlfb3B0aW9uc4+qbGltaXRfdHlwZaVUaWNrc7F0eXBlX3JhbmRvbV92YWx1ZQSoaW52ZXJ0ZXLCqWxpbWl0X21pbjqqbGVmdF9saW1pdDymaml0dGVyw6tyaWdodF9saW1pdDysbGltaXRfdGltaW5nAaxmcmVlc3RhbmRpbmeoRGlzYWJsZWSsbGltaXRfdGlja19sHKR0eXBlplN0YXRpY6xsaW1pdF90aWNrX3I6sHR5cGVfdGlja3NfdmFsdWUEqWxpbWl0X21heDqmbWFzdGVyAah0aWNrYmFzZalOZXZlcmxvc2WnZGVsYXlfMQKnZGVsYXlfMhSkYm9kecOnZGVsYXlfNAGnZGVsYXlfNQWnZGVsYXlfNgOnZGVsYXlfNwKudGlja2Jhc2VfY2hva2UQsnRpY2tiYXNlX3JuZG1fdHlwZadEZWZhdWx0qm1vZGlmaWVyXzH/rXRpY2tiYXNlX3JuZG0Cr3RpY2tiYXNlX3JuZG1fMhaqbW9kaWZpZXJfMgGqdGlja2Jhc2VfMQKueWF3X29wdGlvbnNfZXiFpWRlbGF5wqxvZmZzZXRfcmlnaHQoq29mZnNldF9sZWZ08K1kZWxheV9zbGlkZXJzBqZtYXN0ZXIAqnRpY2tiYXNlXzMQqm1vZGlmaWVyXzT7qnRpY2tiYXNlXzQPqnlhd19vZmZzZXQAqnRpY2tiYXNlXzUPqG1vZGlmaWVyqERpc2FibGVkqnRpY2tiYXNlXzYQqm1vZGlmaWVyXzYbp2RlbGF5XzMUqnRpY2tiYXNlXzcQr21vZGlmaWVyX29mZnNldACnZGVsYXlfOAKqbW9kaWZpZXJfNwCwbW9kaWZpZXJfb3B0aW9uc4KpcmFuZG9taXplwqdzbGlkZXJzA6ptb2RpZmllcl8z0M+wdGlja2Jhc2Vfc2xpZGVycwOqbW9kaWZpZXJfNRqqbW9kaWZpZXJfOACoeWF3X21vZGUCqnRpY2tiYXNlXzIWsnRpY2tiYXNlX3JhbmRvbWl6ZcOqdGlja2Jhc2VfOBCS3gAnrGJvZHlfb3B0aW9uc4+qbGltaXRfdHlwZaZTdGF0aWOxdHlwZV9yYW5kb21fdmFsdWUEqGludmVydGVywqlsaW1pdF9taW4AqmxlZnRfbGltaXQ8pmppdHRlcsOrcmlnaHRfbGltaXQ8rGxpbWl0X3RpbWluZwKsZnJlZXN0YW5kaW5np0RlZmF1bHSsbGltaXRfdGlja19sOqR0eXBlplN0YXRpY6xsaW1pdF90aWNrX3I6sHR5cGVfdGlja3NfdmFsdWUEqWxpbWl0X21heDymbWFzdGVyAKh0aWNrYmFzZalOZXZlcmxvc2WnZGVsYXlfMRCnZGVsYXlfMgekYm9kecOnZGVsYXlfNAKnZGVsYXlfNQKnZGVsYXlfNgKnZGVsYXlfNwKudGlja2Jhc2VfY2hva2UQsnRpY2tiYXNlX3JuZG1fdHlwZadEZWZhdWx0qm1vZGlmaWVyXzEErXRpY2tiYXNlX3JuZG0Pr3RpY2tiYXNlX3JuZG1fMhCqbW9kaWZpZXJfMvyqdGlja2Jhc2VfMQ+ueWF3X29wdGlvbnNfZXiFpWRlbGF5wqxvZmZzZXRfcmlnaHQAq29mZnNldF9sZWZ0AK1kZWxheV9zbGlkZXJzBaZtYXN0ZXIAqnRpY2tiYXNlXzMPqm1vZGlmaWVyXzQAqnRpY2tiYXNlXzQQqnlhd19vZmZzZXQAqnRpY2tiYXNlXzUQqG1vZGlmaWVyqERpc2FibGVkqnRpY2tiYXNlXzYPqm1vZGlmaWVyXzYAp2RlbGF5XzMCqnRpY2tiYXNlXzcQr21vZGlmaWVyX29mZnNldP+nZGVsYXlfOAKqbW9kaWZpZXJfNwCwbW9kaWZpZXJfb3B0aW9uc4KpcmFuZG9taXplwqdzbGlkZXJzBaptb2RpZmllcl8zALB0aWNrYmFzZV9zbGlkZXJzA6ptb2RpZmllcl81AKptb2RpZmllcl84AKh5YXdfbW9kZQKqdGlja2Jhc2VfMhCydGlja2Jhc2VfcmFuZG9taXplw6p0aWNrYmFzZV84D94AJ6xib2R5X29wdGlvbnOPqmxpbWl0X3R5cGWmU3RhdGljsXR5cGVfcmFuZG9tX3ZhbHVlBKhpbnZlcnRlcsKpbGltaXRfbWluAKpsZWZ0X2xpbWl0PKZqaXR0ZXLDq3JpZ2h0X2xpbWl0PKxsaW1pdF90aW1pbmcCrGZyZWVzdGFuZGluZ6dEZWZhdWx0rGxpbWl0X3RpY2tfbDqkdHlwZaZTdGF0aWOsbGltaXRfdGlja19yOrB0eXBlX3RpY2tzX3ZhbHVlBKlsaW1pdF9tYXg8pm1hc3RlcgCodGlja2Jhc2WpTmV2ZXJsb3Nlp2RlbGF5XzEQp2RlbGF5XzIHpGJvZHnDp2RlbGF5XzQCp2RlbGF5XzUCp2RlbGF5XzYCp2RlbGF5XzcCrnRpY2tiYXNlX2Nob2tlELJ0aWNrYmFzZV9ybmRtX3R5cGWnRGVmYXVsdKptb2RpZmllcl8xBK10aWNrYmFzZV9ybmRtD690aWNrYmFzZV9ybmRtXzIQqm1vZGlmaWVyXzL8qnRpY2tiYXNlXzEPrnlhd19vcHRpb25zX2V4haVkZWxhecKsb2Zmc2V0X3JpZ2h0AKtvZmZzZXRfbGVmdACtZGVsYXlfc2xpZGVycwWmbWFzdGVyAKp0aWNrYmFzZV8zD6ptb2RpZmllcl80AKp0aWNrYmFzZV80D6p5YXdfb2Zmc2V0AKp0aWNrYmFzZV81EKhtb2RpZmllcqhEaXNhYmxlZKp0aWNrYmFzZV82D6ptb2RpZmllcl82AKdkZWxheV8zAqp0aWNrYmFzZV83EK9tb2RpZmllcl9vZmZzZXT/p2RlbGF5XzgCqm1vZGlmaWVyXzcAsG1vZGlmaWVyX29wdGlvbnOCqXJhbmRvbWl6ZcKnc2xpZGVycwWqbW9kaWZpZXJfMwCwdGlja2Jhc2Vfc2xpZGVycwOqbW9kaWZpZXJfNQCqbW9kaWZpZXJfOACoeWF3X21vZGUCqnRpY2tiYXNlXzIQsnRpY2tiYXNlX3JhbmRvbWl6ZcOqdGlja2Jhc2VfOA+S3gAnrGJvZHlfb3B0aW9uc4+qbGltaXRfdHlwZaZTdGF0aWOxdHlwZV9yYW5kb21fdmFsdWUEqGludmVydGVywqlsaW1pdF9taW46qmxlZnRfbGltaXQ8pmppdHRlcsOrcmlnaHRfbGltaXQ8rGxpbWl0X3RpbWluZwKsZnJlZXN0YW5kaW5np0RlZmF1bHSsbGltaXRfdGlja19sOqR0eXBlplN0YXRpY6xsaW1pdF90aWNrX3I6sHR5cGVfdGlja3NfdmFsdWUEqWxpbWl0X21heDqmbWFzdGVyAah0aWNrYmFzZalOZXZlcmxvc2WnZGVsYXlfMQKnZGVsYXlfMhSkYm9kecOnZGVsYXlfNAKnZGVsYXlfNQKnZGVsYXlfNgKnZGVsYXlfNwKudGlja2Jhc2VfY2hva2UQsnRpY2tiYXNlX3JuZG1fdHlwZadEZWZhdWx0qm1vZGlmaWVyXzEArXRpY2tiYXNlX3JuZG0Pr3RpY2tiYXNlX3JuZG1fMhCqbW9kaWZpZXJfMgCqdGlja2Jhc2VfMQ+ueWF3X29wdGlvbnNfZXiFpWRlbGF5wqxvZmZzZXRfcmlnaHQAq29mZnNldF9sZWZ0AK1kZWxheV9zbGlkZXJzA6ZtYXN0ZXIAqnRpY2tiYXNlXzMPqm1vZGlmaWVyXzQAqnRpY2tiYXNlXzQPqnlhd19vZmZzZXQAqnRpY2tiYXNlXzUPqG1vZGlmaWVyqERpc2FibGVkqnRpY2tiYXNlXzYQqm1vZGlmaWVyXzYAp2RlbGF5XzMCqnRpY2tiYXNlXzcPr21vZGlmaWVyX29mZnNldACnZGVsYXlfOAKqbW9kaWZpZXJfNwCwbW9kaWZpZXJfb3B0aW9uc4KpcmFuZG9taXplwqdzbGlkZXJzA6ptb2RpZmllcl8zALB0aWNrYmFzZV9zbGlkZXJzA6ptb2RpZmllcl81AKptb2RpZmllcl84AKh5YXdfbW9kZQGqdGlja2Jhc2VfMhCydGlja2Jhc2VfcmFuZG9taXplw6p0aWNrYmFzZV84EN4AJ6xib2R5X29wdGlvbnOPqmxpbWl0X3R5cGWmU3RhdGljsXR5cGVfcmFuZG9tX3ZhbHVlBKhpbnZlcnRlcsKpbGltaXRfbWluOqpsZWZ0X2xpbWl0PKZqaXR0ZXLDq3JpZ2h0X2xpbWl0PKxsaW1pdF90aW1pbmcCrGZyZWVzdGFuZGluZ6dEZWZhdWx0rGxpbWl0X3RpY2tfbDqkdHlwZaZTdGF0aWOsbGltaXRfdGlja19yOrB0eXBlX3RpY2tzX3ZhbHVlBKlsaW1pdF9tYXg6pm1hc3RlcgGodGlja2Jhc2WpTmV2ZXJsb3Nlp2RlbGF5XzECp2RlbGF5XzIUpGJvZHnDp2RlbGF5XzQCp2RlbGF5XzUCp2RlbGF5XzYCp2RlbGF5XzcCrnRpY2tiYXNlX2Nob2tlELJ0aWNrYmFzZV9ybmRtX3R5cGWnRGVmYXVsdKptb2RpZmllcl8xAK10aWNrYmFzZV9ybmRtD690aWNrYmFzZV9ybmRtXzIQqm1vZGlmaWVyXzIAqnRpY2tiYXNlXzEPrnlhd19vcHRpb25zX2V4haVkZWxhecKsb2Zmc2V0X3JpZ2h0AKtvZmZzZXRfbGVmdACtZGVsYXlfc2xpZGVycwOmbWFzdGVyAKp0aWNrYmFzZV8zD6ptb2RpZmllcl80AKp0aWNrYmFzZV80D6p5YXdfb2Zmc2V0AKp0aWNrYmFzZV81D6htb2RpZmllcqhEaXNhYmxlZKp0aWNrYmFzZV82D6ptb2RpZmllcl82AKdkZWxheV8zAqp0aWNrYmFzZV83D69tb2RpZmllcl9vZmZzZXQAp2RlbGF5XzgCqm1vZGlmaWVyXzcAsG1vZGlmaWVyX29wdGlvbnOCqXJhbmRvbWl6ZcKnc2xpZGVycwOqbW9kaWZpZXJfMwCwdGlja2Jhc2Vfc2xpZGVycwOqbW9kaWZpZXJfNQCqbW9kaWZpZXJfOACoeWF3X21vZGUBqnRpY2tiYXNlXzIQsnRpY2tiYXNlX3JhbmRvbWl6ZcOqdGlja2Jhc2VfOA/eACenbGVhbmluZwCnZmFsbGluZwCoY2xhbl90YWfDp3dhbGtpbmcAs2NsaWVudHNpZGVfbmlja25hbWXCrm5vX2ZhbGxfZGFtYWdlw7xhbGxvd19sZWFuaW5nX3doaWxlX3N0YW5kaW5nwqtmYXN0X2xhZGRlcsOqZWFydGhxdWFrZcKydW5sb2NrX2Zha2VsYXRlbmN5w61hcnJvd3NfYWNjZW50qSNFM0I3RDlFNLBmb3JjZV90ZWFtYWltYm90wqthcnJvd3NfZm9udKRCb2xks2ZyZWV6ZXRpbWVfZmFrZWR1Y2vDrmFycm93c19mb3J3YXJkoV6wZGFtYWdlX2luZGljYXRvcsOrYXJyb3dzX2xlZnShPKpoaXRtYXJrZXJzk6lTY3JlZW4gMkSoV29ybGQgM0ShfrB+Y3VzdG9tX2Zha2VkdWNrgaVzY2FsZcyWrX5jdXN0b21fc2NvcGWFp3JvdGF0ZWTCpHNpemXNASyrbWFpbl9hY2NlbnSpI0ZGRkZGRjhGo2dhcAqrZWRnZV9hY2NlbnSpI0ZGRkZGRjAwuH5rZWVwX21vZGVsX3RyYW5zcGFyZW5jeYGlc2NhbGUKpmFkZG9uc5a0RGlzYWJsZSBmb290IHNoYWRvd3O6RGlzYWJsZSB1c2Ugb3BlbnMgYnV5IG1lbnW8Q2xlYXIgY29uc29sZSBvbiByb3VuZCBzdGFydK1Qcm9wZXIgc2t5Ym94t0Rpc2FibGUgcmFnZG9sbCBwaHlzaWNzoX6pdmlld21vZGVsiKlsZWZ0X2hhbmTCpmF4aXNfefCjZm92QqZheGlzX3oCqnJpZ2h0X2hhbmTCqW1haW5faGFuZKRMZWZ0qWNzY29fcm9sbMKmYXhpc1947KxzY3JlZW5fY29sb3KpI0ZGRkZGRkZGr3NjcmVlbl9kdXJhdGlvbgerd29ybGRfY29sb3KTplNpbXBsZakjRkZGRkZGOUKhfq53b3JsZF9kdXJhdGlvbgqrd2Fsa2luZ19kaXIyrXdhbGtpbmdfZGlyXzIAr2N1c3RvbV9mYWtlZHVja8Omc2t5Ym94pU5pZ2h0tH5jbGllbnRzaWRlX25pY2tuYW1lgaVpbnB1dKhsYWdzaWdodKpsb2dfZXZlbnRzha1wcmVmaXhfYWNjZW50qSNGRkZGRkZGRqlwdXJjaGFzZXPDpnByZWZpeKJucKttYWluX2FjY2VudKkjRkZGRkZGRkasZGFtYWdlX2RlYWx0w61tYW51YWxfYXJyb3dzw6thc3BlY3RyYXRpb4Glc2NhbGV9rGN1c3RvbV9zY29wZcOtaW50ZXJwb2xhdGluZwmsYXJyb3dzX3JpZ2h0oT63a2VlcF9tb2RlbF90cmFuc3BhcmVuY3nD";
        end;
        if not self.database[pui.string("\v\226\128\162  \rSnapper")] or #self.database == 0 then
            self.database[pui.string("\v\226\128\162  \rSnapper")] = "lIalYWJvdXQCsXdhdGVybWFya19vcHRpb25zjattYWluX2FjY2VudKkjRkZGRkZGNDmvZ3JhZGllbnRfc3dpdGNowqVsYWJlbKhzbmFwc2hvdLNncmFkaWVudF9zYXR1cmF0aW9uAKVwb3Nfec0EJLBncmFkaWVudF9yYWluYm93wqVwb3NfeM0DwKxncmFkaWVudF9odWUArmdyYWRpZW50X3NwZWVkAa1wcmVmaXhfYWNjZW50qSNDQkNCRjZGRqRmb250pEJvbGSucG9zdGZpeF9hY2NlbnSpI0ZGRkZGRkZGpm1hc3RlcgCrcHJlc2V0X2xpc3QItHByb2dyZXNzX3ZlcnNpb25fYmFyAaxwcmVzZXRfaW5wdXSnU25hcHBlcq5hY3RpdmVfc2NyaXB0cwGLrmZvcmNlX2JyZWFrX2xjmtkmB3tMaW5rIEFjdGl2ZX3vhoMgICAgIAdERUZBVUxUU3RhbmRpbmfZJAd7TGluayBBY3RpdmV975yMICAgIAdERUZBVUxUUnVubmluZ9klB3tMaW5rIEFjdGl2ZX3vlZQgICAgIAdERUZBVUxUU2xvd2luZ9klB3tMaW5rIEFjdGl2ZX3vhpMgICAHREVGQVVMVENyb3VjaGluZ9klB3tMaW5rIEFjdGl2ZX3ui44gICAgB0RFRkFVTFRTbmVha2luZ9kgB3tMaW5rIEFjdGl2ZX3ulYYgICAgB0RFRkFVTFRBaXLZKAd7TGluayBBY3RpdmV97pWHICAHREVGQVVMVEFpciBDcm91Y2hpbmfZKAd7TGluayBBY3RpdmV97pOBICAgB0RFRkFVTFRGcmVlc3RhbmRpbmfZIgd7TGluayBBY3RpdmV974G5ICAHREVGQVVMVE1hbnVhbHOhfqpoaWRlX3Nob3RzqEJyZWFrIExDrGZyZWVzdGFuZGluZ8Ktb3B0aW9uc190YWJsZYutZmFrZV9sYWdfdHlwZalBbHdheXMgb26mdHdlYWtzkaF+rHR3ZWFrc19zcGVlZAGuYXZvaWRfYmFja3N0YWLDrHR3ZWFrc19waXRjaKhEaXNhYmxlZKlzYWZlX2hlYWSU2SYHe0xpbmsgQWN0aXZlfe+GgyAgICAgB0RFRkFVTFRTdGFuZGluZ9laB3tMaW5rIEFjdGl2ZX3vhpMgICAHREVGQVVMVENyb3VjaGluZyAgB3tTbWFsbCBUZXh0fSsgIAd7TGluayBBY3RpdmV97ouOICAHREVGQVVMVFNuZWFraW5n2U0He0xpbmsgQWN0aXZlfe6VhyAgB0RFRkFVTFRBaXIgQ3JvdWNoaW5nICAHe1NtYWxsIFRleHR9KyAgB0RFRkFVTFRLbmlmZS9UYXNlcqF+r3R3ZWFrc195YXdfdHlwZaRTcGlus3R3ZWFrc19yaWdodF9vZmZzZXQesnR3ZWFrc19sZWZ0X29mZnNldOKoZmFrZV9sYWfCrHR3ZWFrc19yYW5nZcy0p2JvZHlfZnPDpnN0YXRlcwepZGlzYWJsZXJzkaF+tGZyZWVzdGFuZGluZ19hbGxvd2Vkw6ptYW51YWxfeWF3qERpc2FibGVksmRpc2FibGVfbGNfZ3JlbmFkZcOldGVhbXMBmZLeACeqbW9kaWZpZXJfMdC4qHRpY2tiYXNlqU5ldmVybG9zZap0aWNrYmFzZV8zEKptb2RpZmllcl8y0LeydGlja2Jhc2VfcmFuZG9taXplw650aWNrYmFzZV9jaG9rZRCqbW9kaWZpZXJfM9C2snRpY2tiYXNlX3JuZG1fdHlwZadEZWZhdWx0qm1vZGlmaWVyXzQArXRpY2tiYXNlX3JuZG0Pqm1vZGlmaWVyXzUAqnRpY2tiYXNlXzgPsHRpY2tiYXNlX3NsaWRlcnMDqm1vZGlmaWVyXzYAqm1vZGlmaWVyXzcArnlhd19vcHRpb25zX2V4hatvZmZzZXRfbGVmdOesb2Zmc2V0X3JpZ2h0KKVkZWxhecOmbWFzdGVyAa1kZWxheV9zbGlkZXJzBah5YXdfbW9kZQKqeWF3X29mZnNldAqkYm9kecOnZGVsYXlfMQWnZGVsYXlfMgWnZGVsYXlfMwGnZGVsYXlfNAGnZGVsYXlfNRSnZGVsYXlfNgKvbW9kaWZpZXJfb2Zmc2V0+6dkZWxheV84ArBtb2RpZmllcl9vcHRpb25zgqlyYW5kb21pemXDp3NsaWRlcnMDqnRpY2tiYXNlXzIQqnRpY2tiYXNlXzUQr3RpY2tiYXNlX3JuZG1fMhCqbW9kaWZpZXJfOACqdGlja2Jhc2VfNBCqdGlja2Jhc2VfNhCqdGlja2Jhc2VfNxCqdGlja2Jhc2VfMQ+nZGVsYXlfNwKobW9kaWZpZXKoRGlzYWJsZWSsYm9keV9vcHRpb25zj6ZqaXR0ZXLDqWxpbWl0X21pbh2sbGltaXRfdGltaW5nBKZtYXN0ZXIBrGxpbWl0X3RpY2tfbDqpbGltaXRfbWF4OqxsaW1pdF90aWNrX3I8sHR5cGVfdGlja3NfdmFsdWUPqmxpbWl0X3R5cGWlVGlja3OxdHlwZV9yYW5kb21fdmFsdWUPpHR5cGWmU3RhdGljqGludmVydGVywqpsZWZ0X2xpbWl0PKxmcmVlc3RhbmRpbmeoRGlzYWJsZWSrcmlnaHRfbGltaXQ83gAnqm1vZGlmaWVyXzHQuKh0aWNrYmFzZalOZXZlcmxvc2WqdGlja2Jhc2VfMw+qbW9kaWZpZXJfMtC3snRpY2tiYXNlX3JhbmRvbWl6ZcOudGlja2Jhc2VfY2hva2UQqm1vZGlmaWVyXzPQtrJ0aWNrYmFzZV9ybmRtX3R5cGWnRGVmYXVsdKptb2RpZmllcl80AK10aWNrYmFzZV9ybmRtD6ptb2RpZmllcl81AKp0aWNrYmFzZV84ELB0aWNrYmFzZV9zbGlkZXJzA6ptb2RpZmllcl82AKptb2RpZmllcl83AK55YXdfb3B0aW9uc19leIWrb2Zmc2V0X2xlZnTnrG9mZnNldF9yaWdodCilZGVsYXnDpm1hc3RlcgGtZGVsYXlfc2xpZGVycwWoeWF3X21vZGUCqnlhd19vZmZzZXQKpGJvZHnDp2RlbGF5XzEFp2RlbGF5XzIFp2RlbGF5XzMBp2RlbGF5XzQBp2RlbGF5XzUUp2RlbGF5XzYCr21vZGlmaWVyX29mZnNldPunZGVsYXlfOAKwbW9kaWZpZXJfb3B0aW9uc4KpcmFuZG9taXplw6dzbGlkZXJzA6p0aWNrYmFzZV8yEKp0aWNrYmFzZV81D690aWNrYmFzZV9ybmRtXzIQqm1vZGlmaWVyXzgAqnRpY2tiYXNlXzQPqnRpY2tiYXNlXzYPqnRpY2tiYXNlXzcQqnRpY2tiYXNlXzEPp2RlbGF5XzcCqG1vZGlmaWVyqERpc2FibGVkrGJvZHlfb3B0aW9uc4+maml0dGVyw6lsaW1pdF9taW4drGxpbWl0X3RpbWluZwSmbWFzdGVyAaxsaW1pdF90aWNrX2w6qWxpbWl0X21heDqsbGltaXRfdGlja19yPLB0eXBlX3RpY2tzX3ZhbHVlD6psaW1pdF90eXBlpVRpY2tzsXR5cGVfcmFuZG9tX3ZhbHVlD6R0eXBlplN0YXRpY6hpbnZlcnRlcsKqbGVmdF9saW1pdDysZnJlZXN0YW5kaW5nqERpc2FibGVkq3JpZ2h0X2xpbWl0PJLeACeqbW9kaWZpZXJfMdC1qHRpY2tiYXNlqU5ldmVybG9zZap0aWNrYmFzZV8zEKptb2RpZmllcl8y0LSydGlja2Jhc2VfcmFuZG9taXplw650aWNrYmFzZV9jaG9rZRCqbW9kaWZpZXJfM9CzsnRpY2tiYXNlX3JuZG1fdHlwZadEZWZhdWx0qm1vZGlmaWVyXzQArXRpY2tiYXNlX3JuZG0Pqm1vZGlmaWVyXzUAqnRpY2tiYXNlXzgQsHRpY2tiYXNlX3NsaWRlcnMDqm1vZGlmaWVyXzYAqm1vZGlmaWVyXzcArnlhd19vcHRpb25zX2V4hatvZmZzZXRfbGVmdOesb2Zmc2V0X3JpZ2h0KKVkZWxhecOmbWFzdGVyAK1kZWxheV9zbGlkZXJzBah5YXdfbW9kZQKqeWF3X29mZnNldASkYm9kecOnZGVsYXlfMQWnZGVsYXlfMgWnZGVsYXlfMwGnZGVsYXlfNAGnZGVsYXlfNQqnZGVsYXlfNgKvbW9kaWZpZXJfb2Zmc2V00K2nZGVsYXlfOAKwbW9kaWZpZXJfb3B0aW9uc4KpcmFuZG9taXplw6dzbGlkZXJzA6p0aWNrYmFzZV8yEKp0aWNrYmFzZV81EK90aWNrYmFzZV9ybmRtXzIQqm1vZGlmaWVyXzgAqnRpY2tiYXNlXzQQqnRpY2tiYXNlXzYPqnRpY2tiYXNlXzcPqnRpY2tiYXNlXzEPp2RlbGF5XzcCqG1vZGlmaWVyqERpc2FibGVkrGJvZHlfb3B0aW9uc4+maml0dGVyw6lsaW1pdF9taW4crGxpbWl0X3RpbWluZw6mbWFzdGVyAKxsaW1pdF90aWNrX2w6qWxpbWl0X21heDqsbGltaXRfdGlja19yPLB0eXBlX3RpY2tzX3ZhbHVlBKpsaW1pdF90eXBlpVRpY2tzsXR5cGVfcmFuZG9tX3ZhbHVlBKR0eXBlplN0YXRpY6hpbnZlcnRlcsKqbGVmdF9saW1pdDysZnJlZXN0YW5kaW5nqERpc2FibGVkq3JpZ2h0X2xpbWl0Ot4AJ6ptb2RpZmllcl8x0LWodGlja2Jhc2WpTmV2ZXJsb3NlqnRpY2tiYXNlXzMQqm1vZGlmaWVyXzLQtLJ0aWNrYmFzZV9yYW5kb21pemXDrnRpY2tiYXNlX2Nob2tlEKptb2RpZmllcl8z0LOydGlja2Jhc2Vfcm5kbV90eXBlp0RlZmF1bHSqbW9kaWZpZXJfNACtdGlja2Jhc2Vfcm5kbQ+qbW9kaWZpZXJfNQCqdGlja2Jhc2VfOA+wdGlja2Jhc2Vfc2xpZGVycwOqbW9kaWZpZXJfNgCqbW9kaWZpZXJfNwCueWF3X29wdGlvbnNfZXiFq29mZnNldF9sZWZ056xvZmZzZXRfcmlnaHQopWRlbGF5w6ZtYXN0ZXIArWRlbGF5X3NsaWRlcnMFqHlhd19tb2RlAqp5YXdfb2Zmc2V0BKRib2R5w6dkZWxheV8xBadkZWxheV8yBadkZWxheV8zAadkZWxheV80AadkZWxheV81CqdkZWxheV82Aq9tb2RpZmllcl9vZmZzZXTQradkZWxheV84ArBtb2RpZmllcl9vcHRpb25zgqlyYW5kb21pemXDp3NsaWRlcnMDqnRpY2tiYXNlXzIQqnRpY2tiYXNlXzUQr3RpY2tiYXNlX3JuZG1fMhCqbW9kaWZpZXJfOACqdGlja2Jhc2VfNA+qdGlja2Jhc2VfNhCqdGlja2Jhc2VfNxCqdGlja2Jhc2VfMQ+nZGVsYXlfNwKobW9kaWZpZXKoRGlzYWJsZWSsYm9keV9vcHRpb25zj6ZqaXR0ZXLDqWxpbWl0X21pbhysbGltaXRfdGltaW5nDqZtYXN0ZXIArGxpbWl0X3RpY2tfbDqpbGltaXRfbWF4OqxsaW1pdF90aWNrX3I8sHR5cGVfdGlja3NfdmFsdWUEqmxpbWl0X3R5cGWlVGlja3OxdHlwZV9yYW5kb21fdmFsdWUEpHR5cGWmU3RhdGljqGludmVydGVywqpsZWZ0X2xpbWl0PKxmcmVlc3RhbmRpbmeoRGlzYWJsZWSrcmlnaHRfbGltaXQ6kt4AJ6ptb2RpZmllcl8xAqh0aWNrYmFzZaZOeWFuemGqdGlja2Jhc2VfMxKqbW9kaWZpZXJfMhuydGlja2Jhc2VfcmFuZG9taXplw650aWNrYmFzZV9jaG9rZRCqbW9kaWZpZXJfMwCydGlja2Jhc2Vfcm5kbV90eXBlp0RlZmF1bHSqbW9kaWZpZXJfNACtdGlja2Jhc2Vfcm5kbQKqbW9kaWZpZXJfNQCqdGlja2Jhc2VfOAuwdGlja2Jhc2Vfc2xpZGVycwiqbW9kaWZpZXJfNgCqbW9kaWZpZXJfNwCueWF3X29wdGlvbnNfZXiFq29mZnNldF9sZWZ00N2sb2Zmc2V0X3JpZ2h0MqVkZWxhecOmbWFzdGVyAa1kZWxheV9zbGlkZXJzBah5YXdfbW9kZQKqeWF3X29mZnNldACkYm9kecOnZGVsYXlfMQqnZGVsYXlfMgqnZGVsYXlfMwKnZGVsYXlfNAKnZGVsYXlfNRSnZGVsYXlfNgKvbW9kaWZpZXJfb2Zmc2V0AadkZWxheV84ArBtb2RpZmllcl9vcHRpb25zgqlyYW5kb21pemXDp3NsaWRlcnMCqnRpY2tiYXNlXzIPqnRpY2tiYXNlXzUJr3RpY2tiYXNlX3JuZG1fMhaqbW9kaWZpZXJfOACqdGlja2Jhc2VfNAKqdGlja2Jhc2VfNhCqdGlja2Jhc2VfNwaqdGlja2Jhc2VfMQunZGVsYXlfNwKobW9kaWZpZXKoRGlzYWJsZWSsYm9keV9vcHRpb25zj6ZqaXR0ZXLDqWxpbWl0X21pbjqsbGltaXRfdGltaW5nCaZtYXN0ZXIArGxpbWl0X3RpY2tfbDqpbGltaXRfbWF4OqxsaW1pdF90aWNrX3I6sHR5cGVfdGlja3NfdmFsdWUGqmxpbWl0X3R5cGWlVGlja3OxdHlwZV9yYW5kb21fdmFsdWUGpHR5cGWlVGlja3OoaW52ZXJ0ZXLCqmxlZnRfbGltaXQ6rGZyZWVzdGFuZGluZ6hEaXNhYmxlZKtyaWdodF9saW1pdDreACeqbW9kaWZpZXJfMQKodGlja2Jhc2WpTmV2ZXJsb3NlqnRpY2tiYXNlXzMQqm1vZGlmaWVyXzIbsnRpY2tiYXNlX3JhbmRvbWl6ZcOudGlja2Jhc2VfY2hva2UQqm1vZGlmaWVyXzMAsnRpY2tiYXNlX3JuZG1fdHlwZadEZWZhdWx0qm1vZGlmaWVyXzQArXRpY2tiYXNlX3JuZG0Pqm1vZGlmaWVyXzUAqnRpY2tiYXNlXzgQsHRpY2tiYXNlX3NsaWRlcnMDqm1vZGlmaWVyXzYAqm1vZGlmaWVyXzcArnlhd19vcHRpb25zX2V4hatvZmZzZXRfbGVmdNDdrG9mZnNldF9yaWdodDKlZGVsYXnDpm1hc3RlcgGtZGVsYXlfc2xpZGVycwWoeWF3X21vZGUCqnlhd19vZmZzZXQApGJvZHnDp2RlbGF5XzEKp2RlbGF5XzIKp2RlbGF5XzMCp2RlbGF5XzQCp2RlbGF5XzUUp2RlbGF5XzYCr21vZGlmaWVyX29mZnNldAGnZGVsYXlfOAKwbW9kaWZpZXJfb3B0aW9uc4KpcmFuZG9taXplw6dzbGlkZXJzAqp0aWNrYmFzZV8yEKp0aWNrYmFzZV81D690aWNrYmFzZV9ybmRtXzIQqm1vZGlmaWVyXzgAqnRpY2tiYXNlXzQPqnRpY2tiYXNlXzYPqnRpY2tiYXNlXzcPqnRpY2tiYXNlXzEPp2RlbGF5XzcCqG1vZGlmaWVyqERpc2FibGVkrGJvZHlfb3B0aW9uc4+maml0dGVyw6lsaW1pdF9taW46rGxpbWl0X3RpbWluZwmmbWFzdGVyAKxsaW1pdF90aWNrX2w6qWxpbWl0X21heDqsbGltaXRfdGlja19yOrB0eXBlX3RpY2tzX3ZhbHVlBqpsaW1pdF90eXBlpVRpY2tzsXR5cGVfcmFuZG9tX3ZhbHVlBqR0eXBlpVRpY2tzqGludmVydGVywqpsZWZ0X2xpbWl0OqxmcmVlc3RhbmRpbmeoRGlzYWJsZWSrcmlnaHRfbGltaXQ6kt4AJ6ptb2RpZmllcl8x0MGodGlja2Jhc2WpTmV2ZXJsb3NlqnRpY2tiYXNlXzMPqm1vZGlmaWVyXzLQwLJ0aWNrYmFzZV9yYW5kb21pemXDrnRpY2tiYXNlX2Nob2tlEKptb2RpZmllcl8z0L+ydGlja2Jhc2Vfcm5kbV90eXBlpFdheXOqbW9kaWZpZXJfNOStdGlja2Jhc2Vfcm5kbQKqbW9kaWZpZXJfNfyqdGlja2Jhc2VfOAewdGlja2Jhc2Vfc2xpZGVycwaqbW9kaWZpZXJfNhCqbW9kaWZpZXJfNyyueWF3X29wdGlvbnNfZXiFq29mZnNldF9sZWZ056xvZmZzZXRfcmlnaHQopWRlbGF5w6ZtYXN0ZXIBrWRlbGF5X3NsaWRlcnMFqHlhd19tb2RlAqp5YXdfb2Zmc2V0CaRib2R5w6dkZWxheV8xBadkZWxheV8yBadkZWxheV8zAadkZWxheV80AadkZWxheV81D6dkZWxheV82DK9tb2RpZmllcl9vZmZzZXQKp2RlbGF5XzgCsG1vZGlmaWVyX29wdGlvbnOCqXJhbmRvbWl6ZcOnc2xpZGVycwOqdGlja2Jhc2VfMgKqdGlja2Jhc2VfNQSvdGlja2Jhc2Vfcm5kbV8yFqptb2RpZmllcl846qp0aWNrYmFzZV80Aqp0aWNrYmFzZV82B6p0aWNrYmFzZV83CKp0aWNrYmFzZV8xA6dkZWxheV83Aqhtb2RpZmllcqhEaXNhYmxlZKxib2R5X29wdGlvbnOPpmppdHRlcsOpbGltaXRfbWluOqxsaW1pdF90aW1pbmcBpm1hc3RlcgGsbGltaXRfdGlja19sHqlsaW1pdF9tYXg8rGxpbWl0X3RpY2tfciGwdHlwZV90aWNrc192YWx1ZRCqbGltaXRfdHlwZaZSYW5kb22xdHlwZV9yYW5kb21fdmFsdWUQpHR5cGWmU3RhdGljqGludmVydGVywqpsZWZ0X2xpbWl0PKxmcmVlc3RhbmRpbmeoRGlzYWJsZWSrcmlnaHRfbGltaXQ83gAnqm1vZGlmaWVyXzHQwah0aWNrYmFzZaZOeWFuemGqdGlja2Jhc2VfMw+qbW9kaWZpZXJfMtDAsnRpY2tiYXNlX3JhbmRvbWl6ZcOudGlja2Jhc2VfY2hva2UQqm1vZGlmaWVyXzPQv7J0aWNrYmFzZV9ybmRtX3R5cGWkV2F5c6ptb2RpZmllcl805K10aWNrYmFzZV9ybmRtAqptb2RpZmllcl81/Kp0aWNrYmFzZV84D7B0aWNrYmFzZV9zbGlkZXJzBqptb2RpZmllcl82EKptb2RpZmllcl83LK55YXdfb3B0aW9uc19leIWrb2Zmc2V0X2xlZnTnrG9mZnNldF9yaWdodCilZGVsYXnDpm1hc3RlcgGtZGVsYXlfc2xpZGVycwWoeWF3X21vZGUCqnlhd19vZmZzZXQJpGJvZHnDp2RlbGF5XzEFp2RlbGF5XzIFp2RlbGF5XzMBp2RlbGF5XzQBp2RlbGF5XzUPp2RlbGF5XzYMr21vZGlmaWVyX29mZnNldAqnZGVsYXlfOAKwbW9kaWZpZXJfb3B0aW9uc4KpcmFuZG9taXplw6dzbGlkZXJzA6p0aWNrYmFzZV8yAqp0aWNrYmFzZV81BK90aWNrYmFzZV9ybmRtXzIWqm1vZGlmaWVyXzjqqnRpY2tiYXNlXzQCqnRpY2tiYXNlXzYHqnRpY2tiYXNlXzcPqnRpY2tiYXNlXzEDp2RlbGF5XzcCqG1vZGlmaWVyqERpc2FibGVkrGJvZHlfb3B0aW9uc4+maml0dGVyw6lsaW1pdF9taW46rGxpbWl0X3RpbWluZwGmbWFzdGVyAaxsaW1pdF90aWNrX2weqWxpbWl0X21heDysbGltaXRfdGlja19yIbB0eXBlX3RpY2tzX3ZhbHVlEKpsaW1pdF90eXBlplJhbmRvbbF0eXBlX3JhbmRvbV92YWx1ZRCkdHlwZaZTdGF0aWOoaW52ZXJ0ZXLCqmxlZnRfbGltaXQ8rGZyZWVzdGFuZGluZ6hEaXNhYmxlZKtyaWdodF9saW1pdDyS3gAnqm1vZGlmaWVyXzHQwah0aWNrYmFzZalOZXZlcmxvc2WqdGlja2Jhc2VfMwKqbW9kaWZpZXJfMtDAsnRpY2tiYXNlX3JhbmRvbWl6ZcOudGlja2Jhc2VfY2hva2UQqm1vZGlmaWVyXzPQv7J0aWNrYmFzZV9ybmRtX3R5cGWkV2F5c6ptb2RpZmllcl80/610aWNrYmFzZV9ybmRtAqptb2RpZmllcl81Aqp0aWNrYmFzZV84CrB0aWNrYmFzZV9zbGlkZXJzBqptb2RpZmllcl82+aptb2RpZmllcl83AK55YXdfb3B0aW9uc19leIWrb2Zmc2V0X2xlZnTnrG9mZnNldF9yaWdodCilZGVsYXnDpm1hc3RlcgGtZGVsYXlfc2xpZGVycwWoeWF3X21vZGUCqnlhd19vZmZzZXQJpGJvZHnDp2RlbGF5XzEFp2RlbGF5XzIFp2RlbGF5XzMBp2RlbGF5XzQBp2RlbGF5XzUUp2RlbGF5XzYTr21vZGlmaWVyX29mZnNldAKnZGVsYXlfOAKwbW9kaWZpZXJfb3B0aW9uc4KpcmFuZG9taXplw6dzbGlkZXJzA6p0aWNrYmFzZV8yAqp0aWNrYmFzZV81Dq90aWNrYmFzZV9ybmRtXzIWqm1vZGlmaWVyXzgAqnRpY2tiYXNlXzQEqnRpY2tiYXNlXzYPqnRpY2tiYXNlXzcNqnRpY2tiYXNlXzEPp2RlbGF5XzcCqG1vZGlmaWVyqERpc2FibGVkrGJvZHlfb3B0aW9uc4+maml0dGVyw6lsaW1pdF9taW46rGxpbWl0X3RpbWluZwOmbWFzdGVyAaxsaW1pdF90aWNrX2w3qWxpbWl0X21heDqsbGltaXRfdGlja19yPLB0eXBlX3RpY2tzX3ZhbHVlEKpsaW1pdF90eXBlpVRpY2tzsXR5cGVfcmFuZG9tX3ZhbHVlEKR0eXBlplN0YXRpY6hpbnZlcnRlcsKqbGVmdF9saW1pdDysZnJlZXN0YW5kaW5nqERpc2FibGVkq3JpZ2h0X2xpbWl0PN4AJ6ptb2RpZmllcl8x0MGodGlja2Jhc2WmTnlhbnphqnRpY2tiYXNlXzMCqm1vZGlmaWVyXzLQwLJ0aWNrYmFzZV9yYW5kb21pemXDrnRpY2tiYXNlX2Nob2tlEKptb2RpZmllcl8z0L+ydGlja2Jhc2Vfcm5kbV90eXBlpFdheXOqbW9kaWZpZXJfNP+tdGlja2Jhc2Vfcm5kbQKqbW9kaWZpZXJfNQKqdGlja2Jhc2VfOA+wdGlja2Jhc2Vfc2xpZGVycweqbW9kaWZpZXJfNvmqbW9kaWZpZXJfNwCueWF3X29wdGlvbnNfZXiFq29mZnNldF9sZWZ056xvZmZzZXRfcmlnaHQopWRlbGF5w6ZtYXN0ZXIBrWRlbGF5X3NsaWRlcnMFqHlhd19tb2RlAqp5YXdfb2Zmc2V0CaRib2R5w6dkZWxheV8xBadkZWxheV8yBadkZWxheV8zAadkZWxheV80AadkZWxheV81FKdkZWxheV82E69tb2RpZmllcl9vZmZzZXQCp2RlbGF5XzgCsG1vZGlmaWVyX29wdGlvbnOCqXJhbmRvbWl6ZcOnc2xpZGVycwOqdGlja2Jhc2VfMgKqdGlja2Jhc2VfNQ6vdGlja2Jhc2Vfcm5kbV8yFqptb2RpZmllcl84AKp0aWNrYmFzZV80BKp0aWNrYmFzZV82C6p0aWNrYmFzZV83A6p0aWNrYmFzZV8xD6dkZWxheV83Aqhtb2RpZmllcqhEaXNhYmxlZKxib2R5X29wdGlvbnOPpmppdHRlcsOpbGltaXRfbWluOqxsaW1pdF90aW1pbmcDpm1hc3RlcgGsbGltaXRfdGlja19sN6lsaW1pdF9tYXg6rGxpbWl0X3RpY2tfcjywdHlwZV90aWNrc192YWx1ZRCqbGltaXRfdHlwZaVUaWNrc7F0eXBlX3JhbmRvbV92YWx1ZRCkdHlwZaZTdGF0aWOoaW52ZXJ0ZXLCqmxlZnRfbGltaXQ8rGZyZWVzdGFuZGluZ6hEaXNhYmxlZKtyaWdodF9saW1pdDyS3gAnqm1vZGlmaWVyXzHQtah0aWNrYmFzZalOZXZlcmxvc2WqdGlja2Jhc2VfMwKqbW9kaWZpZXJfMtC0snRpY2tiYXNlX3JhbmRvbWl6ZcOudGlja2Jhc2VfY2hva2UQqm1vZGlmaWVyXzPQs7J0aWNrYmFzZV9ybmRtX3R5cGWnRGVmYXVsdKptb2RpZmllcl80AK10aWNrYmFzZV9ybmRtAqptb2RpZmllcl81AKp0aWNrYmFzZV84ArB0aWNrYmFzZV9zbGlkZXJzBqptb2RpZmllcl82AKptb2RpZmllcl83AK55YXdfb3B0aW9uc19leIWrb2Zmc2V0X2xlZnQArG9mZnNldF9yaWdodAClZGVsYXnCpm1hc3RlcgCtZGVsYXlfc2xpZGVycwKoeWF3X21vZGUBqnlhd19vZmZzZXQApGJvZHnDp2RlbGF5XzECp2RlbGF5XzIFp2RlbGF5XzMOp2RlbGF5XzQNp2RlbGF5XzUIp2RlbGF5XzYIr21vZGlmaWVyX29mZnNldAqnZGVsYXlfOBGwbW9kaWZpZXJfb3B0aW9uc4KpcmFuZG9taXplw6dzbGlkZXJzA6p0aWNrYmFzZV8yB6p0aWNrYmFzZV81Ba90aWNrYmFzZV9ybmRtXzIQqm1vZGlmaWVyXzgAqnRpY2tiYXNlXzQDqnRpY2tiYXNlXzYOqnRpY2tiYXNlXzcFqnRpY2tiYXNlXzEPp2RlbGF5XzcEqG1vZGlmaWVyqERpc2FibGVkrGJvZHlfb3B0aW9uc4+maml0dGVyw6lsaW1pdF9taW4crGxpbWl0X3RpbWluZwGmbWFzdGVyAKxsaW1pdF90aWNrX2wwqWxpbWl0X21heDqsbGltaXRfdGlja19yOrB0eXBlX3RpY2tzX3ZhbHVlBKpsaW1pdF90eXBlplN0YXRpY7F0eXBlX3JhbmRvbV92YWx1ZQSkdHlwZaZTdGF0aWOoaW52ZXJ0ZXLCqmxlZnRfbGltaXQ8rGZyZWVzdGFuZGluZ6hSZXZlcnNlZKtyaWdodF9saW1pdDzeACeqbW9kaWZpZXJfMdC1qHRpY2tiYXNlqU5ldmVybG9zZap0aWNrYmFzZV8zD6ptb2RpZmllcl8y0LSydGlja2Jhc2VfcmFuZG9taXplw650aWNrYmFzZV9jaG9rZRCqbW9kaWZpZXJfM9CzsnRpY2tiYXNlX3JuZG1fdHlwZadEZWZhdWx0qm1vZGlmaWVyXzQArXRpY2tiYXNlX3JuZG0Cqm1vZGlmaWVyXzUAqnRpY2tiYXNlXzgPsHRpY2tiYXNlX3NsaWRlcnMDqm1vZGlmaWVyXzYAqm1vZGlmaWVyXzcArnlhd19vcHRpb25zX2V4hatvZmZzZXRfbGVmdACsb2Zmc2V0X3JpZ2h0AKVkZWxhecKmbWFzdGVyAK1kZWxheV9zbGlkZXJzAqh5YXdfbW9kZQGqeWF3X29mZnNldACkYm9kecOnZGVsYXlfMQKnZGVsYXlfMgWnZGVsYXlfMw6nZGVsYXlfNA2nZGVsYXlfNQinZGVsYXlfNgivbW9kaWZpZXJfb2Zmc2V0CqdkZWxheV84EbBtb2RpZmllcl9vcHRpb25zgqlyYW5kb21pemXDp3NsaWRlcnMDqnRpY2tiYXNlXzIWqnRpY2tiYXNlXzUQr3RpY2tiYXNlX3JuZG1fMhaqbW9kaWZpZXJfOACqdGlja2Jhc2VfNBCqdGlja2Jhc2VfNg+qdGlja2Jhc2VfNxCqdGlja2Jhc2VfMQKnZGVsYXlfNwSobW9kaWZpZXKoRGlzYWJsZWSsYm9keV9vcHRpb25zj6ZqaXR0ZXLDqWxpbWl0X21pbhysbGltaXRfdGltaW5nAaZtYXN0ZXIArGxpbWl0X3RpY2tfbDCpbGltaXRfbWF4OqxsaW1pdF90aWNrX3I6sHR5cGVfdGlja3NfdmFsdWUEqmxpbWl0X3R5cGWmU3RhdGljsXR5cGVfcmFuZG9tX3ZhbHVlBKR0eXBlplN0YXRpY6hpbnZlcnRlcsKqbGVmdF9saW1pdDysZnJlZXN0YW5kaW5nqFJldmVyc2Vkq3JpZ2h0X2xpbWl0PJLeACeqbW9kaWZpZXJfMdC8qHRpY2tiYXNlqU5ldmVybG9zZap0aWNrYmFzZV8zBqptb2RpZmllcl8y0LuydGlja2Jhc2VfcmFuZG9taXplw650aWNrYmFzZV9jaG9rZRCqbW9kaWZpZXJfM9C6snRpY2tiYXNlX3JuZG1fdHlwZadEZWZhdWx0qm1vZGlmaWVyXzQArXRpY2tiYXNlX3JuZG0Cqm1vZGlmaWVyXzUAqnRpY2tiYXNlXzgJsHRpY2tiYXNlX3NsaWRlcnMIqm1vZGlmaWVyXzYAqm1vZGlmaWVyXzcArnlhd19vcHRpb25zX2V4hatvZmZzZXRfbGVmdOesb2Zmc2V0X3JpZ2h0KKVkZWxhecOmbWFzdGVyAa1kZWxheV9zbGlkZXJzBah5YXdfbW9kZQKqeWF3X29mZnNldAmkYm9kecOnZGVsYXlfMQWnZGVsYXlfMgWnZGVsYXlfMwGnZGVsYXlfNAGnZGVsYXlfNQ+nZGVsYXlfNgOvbW9kaWZpZXJfb2Zmc2V0+qdkZWxheV84ArBtb2RpZmllcl9vcHRpb25zgqlyYW5kb21pemXDp3NsaWRlcnMDqnRpY2tiYXNlXzIJqnRpY2tiYXNlXzUMr3RpY2tiYXNlX3JuZG1fMhaqbW9kaWZpZXJfOACqdGlja2Jhc2VfNAKqdGlja2Jhc2VfNgeqdGlja2Jhc2VfNwKqdGlja2Jhc2VfMQSnZGVsYXlfNwKobW9kaWZpZXKoRGlzYWJsZWSsYm9keV9vcHRpb25zj6ZqaXR0ZXLDqWxpbWl0X21pbjqsbGltaXRfdGltaW5nDqZtYXN0ZXIArGxpbWl0X3RpY2tfbBypbGltaXRfbWF4OqxsaW1pdF90aWNrX3I6sHR5cGVfdGlja3NfdmFsdWUEqmxpbWl0X3R5cGWmU3RhdGljsXR5cGVfcmFuZG9tX3ZhbHVlBKR0eXBlplN0YXRpY6hpbnZlcnRlcsKqbGVmdF9saW1pdDysZnJlZXN0YW5kaW5nqERpc2FibGVkq3JpZ2h0X2xpbWl0PN4AJ6ptb2RpZmllcl8x0LyodGlja2Jhc2WpTmV2ZXJsb3NlqnRpY2tiYXNlXzMQqm1vZGlmaWVyXzLQu7J0aWNrYmFzZV9yYW5kb21pemXDrnRpY2tiYXNlX2Nob2tlEKptb2RpZmllcl8z0LqydGlja2Jhc2Vfcm5kbV90eXBlp0RlZmF1bHSqbW9kaWZpZXJfNACtdGlja2Jhc2Vfcm5kbQKqbW9kaWZpZXJfNQCqdGlja2Jhc2VfOBCwdGlja2Jhc2Vfc2xpZGVycwOqbW9kaWZpZXJfNgCqbW9kaWZpZXJfNwCueWF3X29wdGlvbnNfZXiFq29mZnNldF9sZWZ056xvZmZzZXRfcmlnaHQopWRlbGF5w6ZtYXN0ZXIBrWRlbGF5X3NsaWRlcnMFqHlhd19tb2RlAqp5YXdfb2Zmc2V0CaRib2R5w6dkZWxheV8xBadkZWxheV8yBadkZWxheV8zAadkZWxheV80AadkZWxheV81D6dkZWxheV82A69tb2RpZmllcl9vZmZzZXT6p2RlbGF5XzgCsG1vZGlmaWVyX29wdGlvbnOCqXJhbmRvbWl6ZcOnc2xpZGVycwOqdGlja2Jhc2VfMhaqdGlja2Jhc2VfNQ+vdGlja2Jhc2Vfcm5kbV8yFqptb2RpZmllcl84AKp0aWNrYmFzZV80D6p0aWNrYmFzZV82EKp0aWNrYmFzZV83EKp0aWNrYmFzZV8xAqdkZWxheV83Aqhtb2RpZmllcqhEaXNhYmxlZKxib2R5X29wdGlvbnOPpmppdHRlcsOpbGltaXRfbWluOqxsaW1pdF90aW1pbmcOpm1hc3RlcgCsbGltaXRfdGlja19sHKlsaW1pdF9tYXg6rGxpbWl0X3RpY2tfcjqwdHlwZV90aWNrc192YWx1ZQSqbGltaXRfdHlwZaZTdGF0aWOxdHlwZV9yYW5kb21fdmFsdWUEpHR5cGWmU3RhdGljqGludmVydGVywqpsZWZ0X2xpbWl0PKxmcmVlc3RhbmRpbmeoRGlzYWJsZWSrcmlnaHRfbGltaXQ8kt4AJ6ptb2RpZmllcl8xBKh0aWNrYmFzZalOZXZlcmxvc2WqdGlja2Jhc2VfMw+qbW9kaWZpZXJfMvyydGlja2Jhc2VfcmFuZG9taXplw650aWNrYmFzZV9jaG9rZRCqbW9kaWZpZXJfMwCydGlja2Jhc2Vfcm5kbV90eXBlp0RlZmF1bHSqbW9kaWZpZXJfNACtdGlja2Jhc2Vfcm5kbQ+qbW9kaWZpZXJfNQCqdGlja2Jhc2VfOA+wdGlja2Jhc2Vfc2xpZGVycwOqbW9kaWZpZXJfNgCqbW9kaWZpZXJfNwCueWF3X29wdGlvbnNfZXiFq29mZnNldF9sZWZ0AKxvZmZzZXRfcmlnaHQApWRlbGF5wqZtYXN0ZXIArWRlbGF5X3NsaWRlcnMFqHlhd19tb2RlAap5YXdfb2Zmc2V0AKRib2R5w6dkZWxheV8xEKdkZWxheV8yB6dkZWxheV8zAqdkZWxheV80AqdkZWxheV81AqdkZWxheV82Aq9tb2RpZmllcl9vZmZzZXT/p2RlbGF5XzgCsG1vZGlmaWVyX29wdGlvbnOCqXJhbmRvbWl6ZcKnc2xpZGVycwWqdGlja2Jhc2VfMhCqdGlja2Jhc2VfNRCvdGlja2Jhc2Vfcm5kbV8yEKptb2RpZmllcl84AKp0aWNrYmFzZV80EKp0aWNrYmFzZV82D6p0aWNrYmFzZV83EKp0aWNrYmFzZV8xD6dkZWxheV83Aqhtb2RpZmllcqhEaXNhYmxlZKxib2R5X29wdGlvbnOPpmppdHRlcsOpbGltaXRfbWluAKxsaW1pdF90aW1pbmcCpm1hc3RlcgGsbGltaXRfdGlja19sOqlsaW1pdF9tYXg8rGxpbWl0X3RpY2tfcjqwdHlwZV90aWNrc192YWx1ZQSqbGltaXRfdHlwZaZTdGF0aWOxdHlwZV9yYW5kb21fdmFsdWUEpHR5cGWmU3RhdGljqGludmVydGVywqpsZWZ0X2xpbWl0PKxmcmVlc3RhbmRpbmenRGVmYXVsdKtyaWdodF9saW1pdDzeACeqbW9kaWZpZXJfMQSodGlja2Jhc2WpTmV2ZXJsb3NlqnRpY2tiYXNlXzMPqm1vZGlmaWVyXzL8snRpY2tiYXNlX3JhbmRvbWl6ZcOudGlja2Jhc2VfY2hva2UQqm1vZGlmaWVyXzMAsnRpY2tiYXNlX3JuZG1fdHlwZadEZWZhdWx0qm1vZGlmaWVyXzQArXRpY2tiYXNlX3JuZG0Pqm1vZGlmaWVyXzUAqnRpY2tiYXNlXzgPsHRpY2tiYXNlX3NsaWRlcnMDqm1vZGlmaWVyXzYAqm1vZGlmaWVyXzcArnlhd19vcHRpb25zX2V4hatvZmZzZXRfbGVmdACsb2Zmc2V0X3JpZ2h0AKVkZWxhecKmbWFzdGVyAK1kZWxheV9zbGlkZXJzBah5YXdfbW9kZQGqeWF3X29mZnNldACkYm9kecOnZGVsYXlfMRCnZGVsYXlfMgenZGVsYXlfMwKnZGVsYXlfNAKnZGVsYXlfNQKnZGVsYXlfNgKvbW9kaWZpZXJfb2Zmc2V0/6dkZWxheV84ArBtb2RpZmllcl9vcHRpb25zgqlyYW5kb21pemXCp3NsaWRlcnMFqnRpY2tiYXNlXzIQqnRpY2tiYXNlXzUQr3RpY2tiYXNlX3JuZG1fMhCqbW9kaWZpZXJfOACqdGlja2Jhc2VfNA+qdGlja2Jhc2VfNg+qdGlja2Jhc2VfNxCqdGlja2Jhc2VfMQ+nZGVsYXlfNwKobW9kaWZpZXKoRGlzYWJsZWSsYm9keV9vcHRpb25zj6ZqaXR0ZXLDqWxpbWl0X21pbgCsbGltaXRfdGltaW5nAqZtYXN0ZXIBrGxpbWl0X3RpY2tfbDqpbGltaXRfbWF4PKxsaW1pdF90aWNrX3I6sHR5cGVfdGlja3NfdmFsdWUEqmxpbWl0X3R5cGWmU3RhdGljsXR5cGVfcmFuZG9tX3ZhbHVlBKR0eXBlplN0YXRpY6hpbnZlcnRlcsKqbGVmdF9saW1pdDysZnJlZXN0YW5kaW5np0RlZmF1bHSrcmlnaHRfbGltaXQ8kt4AJ6ptb2RpZmllcl8xAKh0aWNrYmFzZalOZXZlcmxvc2WqdGlja2Jhc2VfMw+qbW9kaWZpZXJfMgCydGlja2Jhc2VfcmFuZG9taXplw650aWNrYmFzZV9jaG9rZRCqbW9kaWZpZXJfMwCydGlja2Jhc2Vfcm5kbV90eXBlp0RlZmF1bHSqbW9kaWZpZXJfNACtdGlja2Jhc2Vfcm5kbQ+qbW9kaWZpZXJfNQCqdGlja2Jhc2VfOBCwdGlja2Jhc2Vfc2xpZGVycwOqbW9kaWZpZXJfNgCqbW9kaWZpZXJfNwCueWF3X29wdGlvbnNfZXiFq29mZnNldF9sZWZ0AKxvZmZzZXRfcmlnaHQApWRlbGF5wqZtYXN0ZXIArWRlbGF5X3NsaWRlcnMDqHlhd19tb2RlAap5YXdfb2Zmc2V0AKRib2R5w6dkZWxheV8xAqdkZWxheV8yFKdkZWxheV8zAqdkZWxheV80AqdkZWxheV81AqdkZWxheV82Aq9tb2RpZmllcl9vZmZzZXQAp2RlbGF5XzgCsG1vZGlmaWVyX29wdGlvbnOCqXJhbmRvbWl6ZcKnc2xpZGVycwOqdGlja2Jhc2VfMhCqdGlja2Jhc2VfNQ+vdGlja2Jhc2Vfcm5kbV8yEKptb2RpZmllcl84AKp0aWNrYmFzZV80D6p0aWNrYmFzZV82EKp0aWNrYmFzZV83D6p0aWNrYmFzZV8xD6dkZWxheV83Aqhtb2RpZmllcqhEaXNhYmxlZKxib2R5X29wdGlvbnOPpmppdHRlcsOpbGltaXRfbWluOqxsaW1pdF90aW1pbmcCpm1hc3RlcgGsbGltaXRfdGlja19sOqlsaW1pdF9tYXg6rGxpbWl0X3RpY2tfcjqwdHlwZV90aWNrc192YWx1ZQSqbGltaXRfdHlwZaZTdGF0aWOxdHlwZV9yYW5kb21fdmFsdWUEpHR5cGWmU3RhdGljqGludmVydGVywqpsZWZ0X2xpbWl0PKxmcmVlc3RhbmRpbmenRGVmYXVsdKtyaWdodF9saW1pdDzeACeqbW9kaWZpZXJfMQCodGlja2Jhc2WpTmV2ZXJsb3NlqnRpY2tiYXNlXzMPqm1vZGlmaWVyXzIAsnRpY2tiYXNlX3JhbmRvbWl6ZcOudGlja2Jhc2VfY2hva2UQqm1vZGlmaWVyXzMAsnRpY2tiYXNlX3JuZG1fdHlwZadEZWZhdWx0qm1vZGlmaWVyXzQArXRpY2tiYXNlX3JuZG0Pqm1vZGlmaWVyXzUAqnRpY2tiYXNlXzgPsHRpY2tiYXNlX3NsaWRlcnMDqm1vZGlmaWVyXzYAqm1vZGlmaWVyXzcArnlhd19vcHRpb25zX2V4hatvZmZzZXRfbGVmdACsb2Zmc2V0X3JpZ2h0AKVkZWxhecKmbWFzdGVyAK1kZWxheV9zbGlkZXJzA6h5YXdfbW9kZQGqeWF3X29mZnNldACkYm9kecOnZGVsYXlfMQKnZGVsYXlfMhSnZGVsYXlfMwKnZGVsYXlfNAKnZGVsYXlfNQKnZGVsYXlfNgKvbW9kaWZpZXJfb2Zmc2V0AKdkZWxheV84ArBtb2RpZmllcl9vcHRpb25zgqlyYW5kb21pemXCp3NsaWRlcnMDqnRpY2tiYXNlXzIQqnRpY2tiYXNlXzUPr3RpY2tiYXNlX3JuZG1fMhCqbW9kaWZpZXJfOACqdGlja2Jhc2VfNA+qdGlja2Jhc2VfNg+qdGlja2Jhc2VfNw+qdGlja2Jhc2VfMQ+nZGVsYXlfNwKobW9kaWZpZXKoRGlzYWJsZWSsYm9keV9vcHRpb25zj6ZqaXR0ZXLDqWxpbWl0X21pbjqsbGltaXRfdGltaW5nAqZtYXN0ZXIBrGxpbWl0X3RpY2tfbDqpbGltaXRfbWF4OqxsaW1pdF90aWNrX3I6sHR5cGVfdGlja3NfdmFsdWUEqmxpbWl0X3R5cGWmU3RhdGljsXR5cGVfcmFuZG9tX3ZhbHVlBKR0eXBlplN0YXRpY6hpbnZlcnRlcsKqbGVmdF9saW1pdDysZnJlZXN0YW5kaW5np0RlZmF1bHSrcmlnaHRfbGltaXQ83gAnr2N1c3RvbV9mYWtlZHVja8OoY2xhbl90YWfCs2NsaWVudHNpZGVfbmlja25hbWXCvGFsbG93X2xlYW5pbmdfd2hpbGVfc3RhbmRpbmfCrGN1c3RvbV9zY29wZcOqZWFydGhxdWFrZcKtYXJyb3dzX2FjY2VudKkjRTNCN0Q5RTSrYXJyb3dzX2ZvbnSkQm9sZK5hcnJvd3NfZm9yd2FyZKFesGRhbWFnZV9pbmRpY2F0b3LDq2Fycm93c19sZWZ0oTyqaGl0bWFya2Vyc5OpU2NyZWVuIDJEqFdvcmxkIDNEoX6rYXNwZWN0cmF0aW+BpXNjYWxlfaxhcnJvd3NfcmlnaHShPrB+Y3VzdG9tX2Zha2VkdWNrgaVzY2FsZcyWtH5jbGllbnRzaWRlX25pY2tuYW1lgaVpbnB1dKhsYWdzaWdodK1+Y3VzdG9tX3Njb3BlhaRzaXplzQEsq21haW5fYWNjZW50qSNGRkZGRkY4RqtlZGdlX2FjY2VudKkjRkZGRkZGMDCncm90YXRlZMKjZ2FwCrh+a2VlcF9tb2RlbF90cmFuc3BhcmVuY3mBpXNjYWxlCql2aWV3bW9kZWyIpmF4aXNfegKpY3Njb19yb2xswqltYWluX2hhbmSkTGVmdKpyaWdodF9oYW5kwqZheGlzX3jsqWxlZnRfaGFuZMKmYXhpc1958KNmb3ZCrHNjcmVlbl9jb2xvcqkjQkY0NzQ3Rkavc2NyZWVuX2R1cmF0aW9uB6t3b3JsZF9jb2xvcpOmU2ltcGxlqSNCRjQ3NDdGRqF+p2xlYW5pbmcArndvcmxkX2R1cmF0aW9uCqdmYWxsaW5nAKt3YWxraW5nX2Rpcgqtd2Fsa2luZ19kaXJfMgCnd2Fsa2luZwCmc2t5Ym94pU5pZ2h0rm5vX2ZhbGxfZGFtYWdlw6ZhZGRvbnOWtERpc2FibGUgZm9vdCBzaGFkb3dzukRpc2FibGUgdXNlIG9wZW5zIGJ1eSBtZW51vENsZWFyIGNvbnNvbGUgb24gcm91bmQgc3RhcnStUHJvcGVyIHNreWJveLdEaXNhYmxlIHJhZ2RvbGwgcGh5c2ljc6F+q2Zhc3RfbGFkZGVyw61tYW51YWxfYXJyb3dzw7J1bmxvY2tfZmFrZWxhdGVuY3nDqmxvZ19ldmVudHOFpnByZWZpeKJucKttYWluX2FjY2VudKkjRkZGRkZGRkatcHJlZml4X2FjY2VudKkjRkZGRkZGRkapcHVyY2hhc2Vzw6xkYW1hZ2VfZGVhbHTDsGZvcmNlX3RlYW1haW1ib3TCt2tlZXBfbW9kZWxfdHJhbnNwYXJlbmN5w7NmcmVlemV0aW1lX2Zha2VkdWNrw61pbnRlcnBvbGF0aW5nDg==";
        end;
        if not self.database[pui.string("\v\226\128\162  \rDefault")] or #self.database == 0 then
            self.database[pui.string("\v\226\128\162  \rDefault")] = "lIaxd2F0ZXJtYXJrX29wdGlvbnONq21haW5fYWNjZW50qSNGRkZGRkY0Oa1wcmVmaXhfYWNjZW50qSNDQkNCRjZGRq5wb3N0Zml4X2FjY2VudKkjRkZGRkZGRkalbGFiZWysc25hcHNob3QubHVhr2dyYWRpZW50X3N3aXRjaMKkZm9udKRCb2xks2dyYWRpZW50X3NhdHVyYXRpb24Apm1hc3RlcgCwZ3JhZGllbnRfcmFpbmJvd8KlcG9zX3jNA8ClcG9zX3nNBCSuZ3JhZGllbnRfc3BlZWQBrGdyYWRpZW50X2h1ZQC0cHJvZ3Jlc3NfdmVyc2lvbl9iYXIBrHByZXNldF9pbnB1dKdTbmFwcGVyrmFjdGl2ZV9zY3JpcHRzAaVhYm91dAKrcHJlc2V0X2xpc3QIi6poaWRlX3Nob3RzqEJyZWFrIExDtGZyZWVzdGFuZGluZ19hbGxvd2Vkw6dib2R5X2Zzw6xmcmVlc3RhbmRpbmfCqWRpc2FibGVyc5Ghfq1vcHRpb25zX3RhYmxli6x0d2Vha3Nfc3BlZWQBpnR3ZWFrc5OmV2FybXVwqk5vIEVuZW1pZXOhfrJ0d2Vha3NfbGVmdF9vZmZzZXTirHR3ZWFrc19waXRjaKhEaXNhYmxlZK5hdm9pZF9iYWNrc3RhYsOpc2FmZV9oZWFklNkmB3tMaW5rIEFjdGl2ZX3vhoMgICAgIAdERUZBVUxUU3RhbmRpbmfZWgd7TGluayBBY3RpdmV974aTICAgB0RFRkFVTFRDcm91Y2hpbmcgIAd7U21hbGwgVGV4dH0rICAHe0xpbmsgQWN0aXZlfe6LjiAgB0RFRkFVTFRTbmVha2luZ9lNB3tMaW5rIEFjdGl2ZX3ulYcgIAdERUZBVUxUQWlyIENyb3VjaGluZyAgB3tTbWFsbCBUZXh0fSsgIAdERUZBVUxUS25pZmUvVGFzZXKhfq90d2Vha3NfeWF3X3R5cGWkU3BpbqhmYWtlX2xhZ8KsdHdlYWtzX3JhbmdlzLStZmFrZV9sYWdfdHlwZalBbHdheXMgb26zdHdlYWtzX3JpZ2h0X29mZnNldB6yZGlzYWJsZV9sY19ncmVuYWRlw6ZzdGF0ZXMIpXRlYW1zAaptYW51YWxfeWF3qERpc2FibGVkrmZvcmNlX2JyZWFrX2xjmtkmB3tMaW5rIEFjdGl2ZX3vhoMgICAgIAdERUZBVUxUU3RhbmRpbmfZJAd7TGluayBBY3RpdmV975yMICAgIAdERUZBVUxUUnVubmluZ9klB3tMaW5rIEFjdGl2ZX3vlZQgICAgIAdERUZBVUxUU2xvd2luZ9klB3tMaW5rIEFjdGl2ZX3vhpMgICAHREVGQVVMVENyb3VjaGluZ9klB3tMaW5rIEFjdGl2ZX3ui44gICAgB0RFRkFVTFRTbmVha2luZ9kgB3tMaW5rIEFjdGl2ZX3ulYYgICAgB0RFRkFVTFRBaXLZKAd7TGluayBBY3RpdmV97pWHICAHREVGQVVMVEFpciBDcm91Y2hpbmfZKAd7TGluayBBY3RpdmV97pOBICAgB0RFRkFVTFRGcmVlc3RhbmRpbmfZIgd7TGluayBBY3RpdmV974G5ICAHREVGQVVMVE1hbnVhbHOhfpmS3gAnrnRpY2tiYXNlX2Nob2tlEKp0aWNrYmFzZV83EK10aWNrYmFzZV9ybmRtD6ptb2RpZmllcl8z0LavdGlja2Jhc2Vfcm5kbV8yELB0aWNrYmFzZV9zbGlkZXJzA6ptb2RpZmllcl80AKptb2RpZmllcl81AKptb2RpZmllcl82AKptb2RpZmllcl83AK55YXdfb3B0aW9uc19leIWtZGVsYXlfc2xpZGVycwGrb2Zmc2V0X2xlZnQKpm1hc3RlcgClZGVsYXnCrG9mZnNldF9yaWdodAqqbW9kaWZpZXJfOACoeWF3X21vZGUBp2RlbGF5XzQCp2RlbGF5XzUCp2RlbGF5XzYCqG1vZGlmaWVypkNlbnRlcqdkZWxheV84Aq9tb2RpZmllcl9vZmZzZXT7sG1vZGlmaWVyX29wdGlvbnOCp3NsaWRlcnMDqXJhbmRvbWl6ZcOydGlja2Jhc2Vfcm5kbV90eXBlp0RlZmF1bHSnZGVsYXlfMQKnZGVsYXlfMhSnZGVsYXlfMwKqdGlja2Jhc2VfNhCqdGlja2Jhc2VfMhCqdGlja2Jhc2VfOA+qeWF3X29mZnNldAqqdGlja2Jhc2VfMxCqdGlja2Jhc2VfNRCsYm9keV9vcHRpb25zj6xsaW1pdF90aWNrX3I6sHR5cGVfdGlja3NfdmFsdWUPsXR5cGVfcmFuZG9tX3ZhbHVlD6psaW1pdF90eXBlplN0YXRpY6hpbnZlcnRlcsKmbWFzdGVyAKxmcmVlc3RhbmRpbmeoRGlzYWJsZWSpbGltaXRfbWluHalsaW1pdF9tYXg6pmppdHRlcsOkdHlwZaZTdGF0aWOsbGltaXRfdGltaW5nAapsZWZ0X2xpbWl0OqxsaW1pdF90aWNrX2wvq3JpZ2h0X2xpbWl0Oqp0aWNrYmFzZV80EKRib2R5w6h0aWNrYmFzZalOZXZlcmxvc2WqbW9kaWZpZXJfMdC4qnRpY2tiYXNlXzEPp2RlbGF5XzcCsnRpY2tiYXNlX3JhbmRvbWl6ZcOqbW9kaWZpZXJfMtC33gAnrnRpY2tiYXNlX2Nob2tlEKp0aWNrYmFzZV83EK10aWNrYmFzZV9ybmRtD6ptb2RpZmllcl8z0LavdGlja2Jhc2Vfcm5kbV8yELB0aWNrYmFzZV9zbGlkZXJzA6ptb2RpZmllcl80AKptb2RpZmllcl81AKptb2RpZmllcl82AKptb2RpZmllcl83AK55YXdfb3B0aW9uc19leIWtZGVsYXlfc2xpZGVycwGrb2Zmc2V0X2xlZnQKpm1hc3RlcgClZGVsYXnCrG9mZnNldF9yaWdodAqqbW9kaWZpZXJfOACoeWF3X21vZGUBp2RlbGF5XzQCp2RlbGF5XzUCp2RlbGF5XzYCqG1vZGlmaWVypkNlbnRlcqdkZWxheV84Aq9tb2RpZmllcl9vZmZzZXT7sG1vZGlmaWVyX29wdGlvbnOCp3NsaWRlcnMDqXJhbmRvbWl6ZcOydGlja2Jhc2Vfcm5kbV90eXBlp0RlZmF1bHSnZGVsYXlfMQKnZGVsYXlfMhSnZGVsYXlfMwKqdGlja2Jhc2VfNg+qdGlja2Jhc2VfMhCqdGlja2Jhc2VfOBCqeWF3X29mZnNldAqqdGlja2Jhc2VfMw+qdGlja2Jhc2VfNQ+sYm9keV9vcHRpb25zj6xsaW1pdF90aWNrX3I6sHR5cGVfdGlja3NfdmFsdWUPsXR5cGVfcmFuZG9tX3ZhbHVlD6psaW1pdF90eXBlplN0YXRpY6hpbnZlcnRlcsKmbWFzdGVyAKxmcmVlc3RhbmRpbmeoRGlzYWJsZWSpbGltaXRfbWluHalsaW1pdF9tYXg6pmppdHRlcsOkdHlwZaZTdGF0aWOsbGltaXRfdGltaW5nAapsZWZ0X2xpbWl0OqxsaW1pdF90aWNrX2wvq3JpZ2h0X2xpbWl0Oqp0aWNrYmFzZV80D6Rib2R5w6h0aWNrYmFzZalOZXZlcmxvc2WqbW9kaWZpZXJfMdC4qnRpY2tiYXNlXzEPp2RlbGF5XzcCsnRpY2tiYXNlX3JhbmRvbWl6ZcOqbW9kaWZpZXJfMtC3kt4AJ650aWNrYmFzZV9jaG9rZRCqdGlja2Jhc2VfNw+tdGlja2Jhc2Vfcm5kbQ+qbW9kaWZpZXJfM9Czr3RpY2tiYXNlX3JuZG1fMhCwdGlja2Jhc2Vfc2xpZGVycwOqbW9kaWZpZXJfNACqbW9kaWZpZXJfNQCqbW9kaWZpZXJfNgCqbW9kaWZpZXJfNwCueWF3X29wdGlvbnNfZXiFrWRlbGF5X3NsaWRlcnMCq29mZnNldF9sZWZ0/KZtYXN0ZXIApWRlbGF5wqxvZmZzZXRfcmlnaHQEqm1vZGlmaWVyXzgAqHlhd19tb2RlAadkZWxheV80AqdkZWxheV81AqdkZWxheV82Aqhtb2RpZmllcqZDZW50ZXKnZGVsYXlfOAKvbW9kaWZpZXJfb2Zmc2V00K2wbW9kaWZpZXJfb3B0aW9uc4Knc2xpZGVycwOpcmFuZG9taXplw7J0aWNrYmFzZV9ybmRtX3R5cGWnRGVmYXVsdKdkZWxheV8xFKdkZWxheV8yAadkZWxheV8zAap0aWNrYmFzZV82D6p0aWNrYmFzZV8yEKp0aWNrYmFzZV84EKp5YXdfb2Zmc2V0BKp0aWNrYmFzZV8zEKp0aWNrYmFzZV81EKxib2R5X29wdGlvbnOPrGxpbWl0X3RpY2tfcjqwdHlwZV90aWNrc192YWx1ZQSxdHlwZV9yYW5kb21fdmFsdWUEqmxpbWl0X3R5cGWmU3RhdGljqGludmVydGVywqZtYXN0ZXIBrGZyZWVzdGFuZGluZ6hEaXNhYmxlZKlsaW1pdF9taW4cqWxpbWl0X21heDqmaml0dGVyw6R0eXBlplN0YXRpY6xsaW1pdF90aW1pbmcOqmxlZnRfbGltaXQ6rGxpbWl0X3RpY2tfbByrcmlnaHRfbGltaXQ6qnRpY2tiYXNlXzQQpGJvZHnDqHRpY2tiYXNlqU5ldmVybG9zZaptb2RpZmllcl8x0LWqdGlja2Jhc2VfMQ+nZGVsYXlfNwKydGlja2Jhc2VfcmFuZG9taXplw6ptb2RpZmllcl8y0LTeACeudGlja2Jhc2VfY2hva2UQqnRpY2tiYXNlXzcQrXRpY2tiYXNlX3JuZG0Pqm1vZGlmaWVyXzPQs690aWNrYmFzZV9ybmRtXzIQsHRpY2tiYXNlX3NsaWRlcnMDqm1vZGlmaWVyXzQAqm1vZGlmaWVyXzUAqm1vZGlmaWVyXzYAqm1vZGlmaWVyXzcArnlhd19vcHRpb25zX2V4ha1kZWxheV9zbGlkZXJzAqtvZmZzZXRfbGVmdPymbWFzdGVyAKVkZWxhecKsb2Zmc2V0X3JpZ2h0BKptb2RpZmllcl84AKh5YXdfbW9kZQGnZGVsYXlfNAKnZGVsYXlfNQKnZGVsYXlfNgKobW9kaWZpZXKmQ2VudGVyp2RlbGF5XzgCr21vZGlmaWVyX29mZnNldNCtsG1vZGlmaWVyX29wdGlvbnOCp3NsaWRlcnMDqXJhbmRvbWl6ZcOydGlja2Jhc2Vfcm5kbV90eXBlp0RlZmF1bHSnZGVsYXlfMRSnZGVsYXlfMgGnZGVsYXlfMwGqdGlja2Jhc2VfNhCqdGlja2Jhc2VfMhCqdGlja2Jhc2VfOA+qeWF3X29mZnNldASqdGlja2Jhc2VfMxCqdGlja2Jhc2VfNRCsYm9keV9vcHRpb25zj6xsaW1pdF90aWNrX3I6sHR5cGVfdGlja3NfdmFsdWUEsXR5cGVfcmFuZG9tX3ZhbHVlBKpsaW1pdF90eXBlplN0YXRpY6hpbnZlcnRlcsKmbWFzdGVyAaxmcmVlc3RhbmRpbmeoRGlzYWJsZWSpbGltaXRfbWluHKlsaW1pdF9tYXg6pmppdHRlcsOkdHlwZaZTdGF0aWOsbGltaXRfdGltaW5nDqpsZWZ0X2xpbWl0OqxsaW1pdF90aWNrX2wcq3JpZ2h0X2xpbWl0Oqp0aWNrYmFzZV80D6Rib2R5w6h0aWNrYmFzZalOZXZlcmxvc2WqbW9kaWZpZXJfMdC1qnRpY2tiYXNlXzEPp2RlbGF5XzcCsnRpY2tiYXNlX3JhbmRvbWl6ZcOqbW9kaWZpZXJfMtC0kt4AJ650aWNrYmFzZV9jaG9rZRCqdGlja2Jhc2VfNwatdGlja2Jhc2Vfcm5kbQ+qbW9kaWZpZXJfMwCvdGlja2Jhc2Vfcm5kbV8yELB0aWNrYmFzZV9zbGlkZXJzCKptb2RpZmllcl80AKptb2RpZmllcl81AKptb2RpZmllcl82AKptb2RpZmllcl83AK55YXdfb3B0aW9uc19leIWtZGVsYXlfc2xpZGVycwGrb2Zmc2V0X2xlZnTQ2qZtYXN0ZXIBpWRlbGF5w6xvZmZzZXRfcmlnaHQsqm1vZGlmaWVyXzgAqHlhd19tb2RlAqdkZWxheV80AqdkZWxheV81AqdkZWxheV82Aqhtb2RpZmllcqUzLVdheadkZWxheV84Aq9tb2RpZmllcl9vZmZzZXQBsG1vZGlmaWVyX29wdGlvbnOCp3NsaWRlcnMCqXJhbmRvbWl6ZcOydGlja2Jhc2Vfcm5kbV90eXBlpFdheXOnZGVsYXlfMQ+nZGVsYXlfMhSnZGVsYXlfMwKqdGlja2Jhc2VfNhCqdGlja2Jhc2VfMg+qdGlja2Jhc2VfOAuqeWF3X29mZnNldACqdGlja2Jhc2VfMxKqdGlja2Jhc2VfNQmsYm9keV9vcHRpb25zj6xsaW1pdF90aWNrX3I6sHR5cGVfdGlja3NfdmFsdWUGsXR5cGVfcmFuZG9tX3ZhbHVlBqpsaW1pdF90eXBlpVRpY2tzqGludmVydGVywqZtYXN0ZXIArGZyZWVzdGFuZGluZ6hEaXNhYmxlZKlsaW1pdF9taW46qWxpbWl0X21heDqmaml0dGVyw6R0eXBlpVRpY2tzrGxpbWl0X3RpbWluZwmqbGVmdF9saW1pdDqsbGltaXRfdGlja19sOqtyaWdodF9saW1pdDqqdGlja2Jhc2VfNAKkYm9kecOodGlja2Jhc2WmTnlhbnphqm1vZGlmaWVyXzECqnRpY2tiYXNlXzELp2RlbGF5XzcCsnRpY2tiYXNlX3JhbmRvbWl6ZcOqbW9kaWZpZXJfMhveACeudGlja2Jhc2VfY2hva2UQqnRpY2tiYXNlXzcPrXRpY2tiYXNlX3JuZG0Pqm1vZGlmaWVyXzMAr3RpY2tiYXNlX3JuZG1fMhCwdGlja2Jhc2Vfc2xpZGVycwOqbW9kaWZpZXJfNACqbW9kaWZpZXJfNQCqbW9kaWZpZXJfNgCqbW9kaWZpZXJfNwCueWF3X29wdGlvbnNfZXiFrWRlbGF5X3NsaWRlcnMBq29mZnNldF9sZWZ00NqmbWFzdGVyAaVkZWxhecOsb2Zmc2V0X3JpZ2h0LKptb2RpZmllcl84AKh5YXdfbW9kZQKnZGVsYXlfNAKnZGVsYXlfNQKnZGVsYXlfNgKobW9kaWZpZXKlMy1XYXmnZGVsYXlfOAKvbW9kaWZpZXJfb2Zmc2V0AbBtb2RpZmllcl9vcHRpb25zgqdzbGlkZXJzAqlyYW5kb21pemXDsnRpY2tiYXNlX3JuZG1fdHlwZadEZWZhdWx0p2RlbGF5XzEPp2RlbGF5XzIUp2RlbGF5XzMCqnRpY2tiYXNlXzYPqnRpY2tiYXNlXzIQqnRpY2tiYXNlXzgQqnlhd19vZmZzZXQAqnRpY2tiYXNlXzMQqnRpY2tiYXNlXzUPrGJvZHlfb3B0aW9uc4+sbGltaXRfdGlja19yOrB0eXBlX3RpY2tzX3ZhbHVlBrF0eXBlX3JhbmRvbV92YWx1ZQaqbGltaXRfdHlwZaVUaWNrc6hpbnZlcnRlcsKmbWFzdGVyAKxmcmVlc3RhbmRpbmeoRGlzYWJsZWSpbGltaXRfbWluOqlsaW1pdF9tYXg6pmppdHRlcsOkdHlwZaVUaWNrc6xsaW1pdF90aW1pbmcJqmxlZnRfbGltaXQ6rGxpbWl0X3RpY2tfbDqrcmlnaHRfbGltaXQ6qnRpY2tiYXNlXzQPpGJvZHnDqHRpY2tiYXNlqU5ldmVybG9zZaptb2RpZmllcl8xAqp0aWNrYmFzZV8xD6dkZWxheV83ArJ0aWNrYmFzZV9yYW5kb21pemXDqm1vZGlmaWVyXzIbkt4AJ650aWNrYmFzZV9jaG9rZRCqdGlja2Jhc2VfNwitdGlja2Jhc2Vfcm5kbQKqbW9kaWZpZXJfM9C/r3RpY2tiYXNlX3JuZG1fMhawdGlja2Jhc2Vfc2xpZGVycwaqbW9kaWZpZXJfNOSqbW9kaWZpZXJfNfyqbW9kaWZpZXJfNhCqbW9kaWZpZXJfNyyueWF3X29wdGlvbnNfZXiFrWRlbGF5X3NsaWRlcnMGq29mZnNldF9sZWZ0CaZtYXN0ZXIApWRlbGF5wqxvZmZzZXRfcmlnaHQJqm1vZGlmaWVyXzjqqHlhd19tb2RlAadkZWxheV80DqdkZWxheV81FKdkZWxheV82DKhtb2RpZmllcqZDZW50ZXKnZGVsYXlfOAKvbW9kaWZpZXJfb2Zmc2V0CrBtb2RpZmllcl9vcHRpb25zgqdzbGlkZXJzA6lyYW5kb21pemXDsnRpY2tiYXNlX3JuZG1fdHlwZaRXYXlzp2RlbGF5XzEJp2RlbGF5XzIKp2RlbGF5XzMRqnRpY2tiYXNlXzYHqnRpY2tiYXNlXzICqnRpY2tiYXNlXzgHqnlhd19vZmZzZXQJqnRpY2tiYXNlXzMPqnRpY2tiYXNlXzUErGJvZHlfb3B0aW9uc4+sbGltaXRfdGlja19yIbB0eXBlX3RpY2tzX3ZhbHVlELF0eXBlX3JhbmRvbV92YWx1ZRCqbGltaXRfdHlwZaZTdGF0aWOoaW52ZXJ0ZXLCpm1hc3RlcgGsZnJlZXN0YW5kaW5nqERpc2FibGVkqWxpbWl0X21pbjCpbGltaXRfbWF4OqZqaXR0ZXLDpHR5cGWmU3RhdGljrGxpbWl0X3RpbWluZwGqbGVmdF9saW1pdB6sbGltaXRfdGlja19sHqtyaWdodF9saW1pdB6qdGlja2Jhc2VfNAKkYm9kecOodGlja2Jhc2WpTmV2ZXJsb3Nlqm1vZGlmaWVyXzHQwap0aWNrYmFzZV8xA6dkZWxheV83ArJ0aWNrYmFzZV9yYW5kb21pemXDqm1vZGlmaWVyXzLQwN4AJ650aWNrYmFzZV9jaG9rZRCqdGlja2Jhc2VfNw+tdGlja2Jhc2Vfcm5kbQKqbW9kaWZpZXJfM9C/r3RpY2tiYXNlX3JuZG1fMhawdGlja2Jhc2Vfc2xpZGVycwaqbW9kaWZpZXJfNOSqbW9kaWZpZXJfNfyqbW9kaWZpZXJfNhCqbW9kaWZpZXJfNyyueWF3X29wdGlvbnNfZXiFrWRlbGF5X3NsaWRlcnMGq29mZnNldF9sZWZ0CaZtYXN0ZXIApWRlbGF5wqxvZmZzZXRfcmlnaHQJqm1vZGlmaWVyXzjqqHlhd19tb2RlAadkZWxheV80DqdkZWxheV81FKdkZWxheV82DKhtb2RpZmllcqZDZW50ZXKnZGVsYXlfOAKvbW9kaWZpZXJfb2Zmc2V0CrBtb2RpZmllcl9vcHRpb25zgqdzbGlkZXJzA6lyYW5kb21pemXDsnRpY2tiYXNlX3JuZG1fdHlwZaRXYXlzp2RlbGF5XzEJp2RlbGF5XzIKp2RlbGF5XzMRqnRpY2tiYXNlXzYHqnRpY2tiYXNlXzICqnRpY2tiYXNlXzgPqnlhd19vZmZzZXQJqnRpY2tiYXNlXzMPqnRpY2tiYXNlXzUErGJvZHlfb3B0aW9uc4+sbGltaXRfdGlja19yIbB0eXBlX3RpY2tzX3ZhbHVlELF0eXBlX3JhbmRvbV92YWx1ZRCqbGltaXRfdHlwZaZTdGF0aWOoaW52ZXJ0ZXLCpm1hc3RlcgGsZnJlZXN0YW5kaW5nqERpc2FibGVkqWxpbWl0X21pbjCpbGltaXRfbWF4OqZqaXR0ZXLDpHR5cGWmU3RhdGljrGxpbWl0X3RpbWluZwGqbGVmdF9saW1pdB6sbGltaXRfdGlja19sHqtyaWdodF9saW1pdB6qdGlja2Jhc2VfNAKkYm9kecOodGlja2Jhc2WmTnlhbnphqm1vZGlmaWVyXzHQwap0aWNrYmFzZV8xA6dkZWxheV83ArJ0aWNrYmFzZV9yYW5kb21pemXDqm1vZGlmaWVyXzLQwJLeACeudGlja2Jhc2VfY2hva2UQqnRpY2tiYXNlXzcNrXRpY2tiYXNlX3JuZG0Cqm1vZGlmaWVyXzPQv690aWNrYmFzZV9ybmRtXzIWsHRpY2tiYXNlX3NsaWRlcnMGqm1vZGlmaWVyXzT/qm1vZGlmaWVyXzUCqm1vZGlmaWVyXzb5qm1vZGlmaWVyXzcArnlhd19vcHRpb25zX2V4ha1kZWxheV9zbGlkZXJzAatvZmZzZXRfbGVmdAmmbWFzdGVyAKVkZWxhecKsb2Zmc2V0X3JpZ2h0Captb2RpZmllcl84AKh5YXdfbW9kZQGnZGVsYXlfNAinZGVsYXlfNQ2nZGVsYXlfNhOobW9kaWZpZXKmQ2VudGVyp2RlbGF5XzgCr21vZGlmaWVyX29mZnNldAKwbW9kaWZpZXJfb3B0aW9uc4Knc2xpZGVycwOpcmFuZG9taXplw7J0aWNrYmFzZV9ybmRtX3R5cGWkV2F5c6dkZWxheV8xBqdkZWxheV8yA6dkZWxheV8zAap0aWNrYmFzZV82D6p0aWNrYmFzZV8yAqp0aWNrYmFzZV84Cqp5YXdfb2Zmc2V0Cap0aWNrYmFzZV8zAqp0aWNrYmFzZV81Dqxib2R5X29wdGlvbnOPrGxpbWl0X3RpY2tfcjqwdHlwZV90aWNrc192YWx1ZRCxdHlwZV9yYW5kb21fdmFsdWUQqmxpbWl0X3R5cGWmU3RhdGljqGludmVydGVywqZtYXN0ZXIBrGZyZWVzdGFuZGluZ6hEaXNhYmxlZKlsaW1pdF9taW46qWxpbWl0X21heDqmaml0dGVyw6R0eXBlplN0YXRpY6xsaW1pdF90aW1pbmcDqmxlZnRfbGltaXQerGxpbWl0X3RpY2tfbCarcmlnaHRfbGltaXQeqnRpY2tiYXNlXzQEpGJvZHnDqHRpY2tiYXNlqU5ldmVybG9zZaptb2RpZmllcl8x0MGqdGlja2Jhc2VfMQ+nZGVsYXlfNwKydGlja2Jhc2VfcmFuZG9taXplw6ptb2RpZmllcl8y0MDeACeudGlja2Jhc2VfY2hva2UQqnRpY2tiYXNlXzcDrXRpY2tiYXNlX3JuZG0Cqm1vZGlmaWVyXzPQv690aWNrYmFzZV9ybmRtXzIWsHRpY2tiYXNlX3NsaWRlcnMHqm1vZGlmaWVyXzT/qm1vZGlmaWVyXzUCqm1vZGlmaWVyXzb5qm1vZGlmaWVyXzcArnlhd19vcHRpb25zX2V4ha1kZWxheV9zbGlkZXJzAatvZmZzZXRfbGVmdAmmbWFzdGVyAKVkZWxhecKsb2Zmc2V0X3JpZ2h0Captb2RpZmllcl84AKh5YXdfbW9kZQGnZGVsYXlfNAinZGVsYXlfNQ2nZGVsYXlfNhOobW9kaWZpZXKmQ2VudGVyp2RlbGF5XzgCr21vZGlmaWVyX29mZnNldAKwbW9kaWZpZXJfb3B0aW9uc4Knc2xpZGVycwOpcmFuZG9taXplw7J0aWNrYmFzZV9ybmRtX3R5cGWkV2F5c6dkZWxheV8xBqdkZWxheV8yA6dkZWxheV8zAap0aWNrYmFzZV82C6p0aWNrYmFzZV8yAqp0aWNrYmFzZV84D6p5YXdfb2Zmc2V0Cap0aWNrYmFzZV8zAqp0aWNrYmFzZV81Dqxib2R5X29wdGlvbnOPrGxpbWl0X3RpY2tfcjqwdHlwZV90aWNrc192YWx1ZRCxdHlwZV9yYW5kb21fdmFsdWUQqmxpbWl0X3R5cGWmU3RhdGljqGludmVydGVywqZtYXN0ZXIBrGZyZWVzdGFuZGluZ6hEaXNhYmxlZKlsaW1pdF9taW46qWxpbWl0X21heDqmaml0dGVyw6R0eXBlplN0YXRpY6xsaW1pdF90aW1pbmcDqmxlZnRfbGltaXQerGxpbWl0X3RpY2tfbCarcmlnaHRfbGltaXQeqnRpY2tiYXNlXzQEpGJvZHnDqHRpY2tiYXNlpk55YW56Yaptb2RpZmllcl8x0MGqdGlja2Jhc2VfMQ+nZGVsYXlfNwKydGlja2Jhc2VfcmFuZG9taXplw6ptb2RpZmllcl8y0MCS3gAnrnRpY2tiYXNlX2Nob2tlEKp0aWNrYmFzZV83Ba10aWNrYmFzZV9ybmRtAqptb2RpZmllcl8z0LOvdGlja2Jhc2Vfcm5kbV8yELB0aWNrYmFzZV9zbGlkZXJzBqptb2RpZmllcl80AKptb2RpZmllcl81AKptb2RpZmllcl82AKptb2RpZmllcl83AK55YXdfb3B0aW9uc19leIWtZGVsYXlfc2xpZGVycwKrb2Zmc2V0X2xlZnQApm1hc3RlcgClZGVsYXnCrG9mZnNldF9yaWdodACqbW9kaWZpZXJfOACoeWF3X21vZGUBp2RlbGF5XzQNp2RlbGF5XzUIp2RlbGF5XzYIqG1vZGlmaWVypkNlbnRlcqdkZWxheV84Ea9tb2RpZmllcl9vZmZzZXQKsG1vZGlmaWVyX29wdGlvbnOCp3NsaWRlcnMDqXJhbmRvbWl6ZcOydGlja2Jhc2Vfcm5kbV90eXBlp0RlZmF1bHSnZGVsYXlfMQKnZGVsYXlfMgWnZGVsYXlfMw6qdGlja2Jhc2VfNg6qdGlja2Jhc2VfMgeqdGlja2Jhc2VfOAKqeWF3X29mZnNldA2qdGlja2Jhc2VfMwKqdGlja2Jhc2VfNQWsYm9keV9vcHRpb25zj6xsaW1pdF90aWNrX3I6sHR5cGVfdGlja3NfdmFsdWUEsXR5cGVfcmFuZG9tX3ZhbHVlBKpsaW1pdF90eXBlplN0YXRpY6hpbnZlcnRlcsKmbWFzdGVyAaxmcmVlc3RhbmRpbmeoRGlzYWJsZWSpbGltaXRfbWluHKlsaW1pdF9tYXg6pmppdHRlcsOkdHlwZaZTdGF0aWOsbGltaXRfdGltaW5nAapsZWZ0X2xpbWl0OqxsaW1pdF90aWNrX2wwq3JpZ2h0X2xpbWl0Oqp0aWNrYmFzZV80A6Rib2R5w6h0aWNrYmFzZalOZXZlcmxvc2WqbW9kaWZpZXJfMdC1qnRpY2tiYXNlXzEPp2RlbGF5XzcEsnRpY2tiYXNlX3JhbmRvbWl6ZcOqbW9kaWZpZXJfMtC03gAnrnRpY2tiYXNlX2Nob2tlEKp0aWNrYmFzZV83EK10aWNrYmFzZV9ybmRtAqptb2RpZmllcl8z0LOvdGlja2Jhc2Vfcm5kbV8yFrB0aWNrYmFzZV9zbGlkZXJzA6ptb2RpZmllcl80AKptb2RpZmllcl81AKptb2RpZmllcl82AKptb2RpZmllcl83AK55YXdfb3B0aW9uc19leIWtZGVsYXlfc2xpZGVycwKrb2Zmc2V0X2xlZnQApm1hc3RlcgClZGVsYXnCrG9mZnNldF9yaWdodACqbW9kaWZpZXJfOACoeWF3X21vZGUBp2RlbGF5XzQNp2RlbGF5XzUIp2RlbGF5XzYIqG1vZGlmaWVypkNlbnRlcqdkZWxheV84Ea9tb2RpZmllcl9vZmZzZXQKsG1vZGlmaWVyX29wdGlvbnOCp3NsaWRlcnMDqXJhbmRvbWl6ZcOydGlja2Jhc2Vfcm5kbV90eXBlp0RlZmF1bHSnZGVsYXlfMQKnZGVsYXlfMgWnZGVsYXlfMw6qdGlja2Jhc2VfNg+qdGlja2Jhc2VfMhaqdGlja2Jhc2VfOA+qeWF3X29mZnNldA2qdGlja2Jhc2VfMw+qdGlja2Jhc2VfNRCsYm9keV9vcHRpb25zj6xsaW1pdF90aWNrX3I6sHR5cGVfdGlja3NfdmFsdWUEsXR5cGVfcmFuZG9tX3ZhbHVlBKpsaW1pdF90eXBlplN0YXRpY6hpbnZlcnRlcsKmbWFzdGVyAaxmcmVlc3RhbmRpbmeoRGlzYWJsZWSpbGltaXRfbWluHKlsaW1pdF9tYXg6pmppdHRlcsOkdHlwZaZTdGF0aWOsbGltaXRfdGltaW5nAapsZWZ0X2xpbWl0OqxsaW1pdF90aWNrX2wwq3JpZ2h0X2xpbWl0Oqp0aWNrYmFzZV80EKRib2R5w6h0aWNrYmFzZalOZXZlcmxvc2WqbW9kaWZpZXJfMdC1qnRpY2tiYXNlXzECp2RlbGF5XzcEsnRpY2tiYXNlX3JhbmRvbWl6ZcOqbW9kaWZpZXJfMtC0kt4AJ650aWNrYmFzZV9jaG9rZRCqdGlja2Jhc2VfNwKtdGlja2Jhc2Vfcm5kbQKqbW9kaWZpZXJfM9C6r3RpY2tiYXNlX3JuZG1fMhawdGlja2Jhc2Vfc2xpZGVycwiqbW9kaWZpZXJfNACqbW9kaWZpZXJfNQCqbW9kaWZpZXJfNgCqbW9kaWZpZXJfNwCueWF3X29wdGlvbnNfZXiFrWRlbGF5X3NsaWRlcnMCq29mZnNldF9sZWZ05aZtYXN0ZXIApWRlbGF5wqxvZmZzZXRfcmlnaHQvqm1vZGlmaWVyXzgAqHlhd19tb2RlAadkZWxheV80AadkZWxheV81BadkZWxheV82A6htb2RpZmllcqZDZW50ZXKnZGVsYXlfOAKvbW9kaWZpZXJfb2Zmc2V0+rBtb2RpZmllcl9vcHRpb25zgqdzbGlkZXJzA6lyYW5kb21pemXDsnRpY2tiYXNlX3JuZG1fdHlwZadEZWZhdWx0p2RlbGF5XzEGp2RlbGF5XzIMp2RlbGF5XzMUqnRpY2tiYXNlXzYHqnRpY2tiYXNlXzIJqnRpY2tiYXNlXzgJqnlhd19vZmZzZXQJqnRpY2tiYXNlXzMGqnRpY2tiYXNlXzUMrGJvZHlfb3B0aW9uc4+sbGltaXRfdGlja19yOrB0eXBlX3RpY2tzX3ZhbHVlBLF0eXBlX3JhbmRvbV92YWx1ZQSqbGltaXRfdHlwZaZTdGF0aWOoaW52ZXJ0ZXLCpm1hc3RlcgGsZnJlZXN0YW5kaW5nqERpc2FibGVkqWxpbWl0X21pbjqpbGltaXRfbWF4OqZqaXR0ZXLDpHR5cGWmU3RhdGljrGxpbWl0X3RpbWluZw6qbGVmdF9saW1pdDqsbGltaXRfdGlja19sHKtyaWdodF9saW1pdDqqdGlja2Jhc2VfNAKkYm9kecOodGlja2Jhc2WpTmV2ZXJsb3Nlqm1vZGlmaWVyXzHQvKp0aWNrYmFzZV8xBKdkZWxheV83ArJ0aWNrYmFzZV9yYW5kb21pemXDqm1vZGlmaWVyXzLQu94AJ650aWNrYmFzZV9jaG9rZRCqdGlja2Jhc2VfNxCtdGlja2Jhc2Vfcm5kbQKqbW9kaWZpZXJfM9C6r3RpY2tiYXNlX3JuZG1fMhawdGlja2Jhc2Vfc2xpZGVycwOqbW9kaWZpZXJfNACqbW9kaWZpZXJfNQCqbW9kaWZpZXJfNgCqbW9kaWZpZXJfNwCueWF3X29wdGlvbnNfZXiFrWRlbGF5X3NsaWRlcnMCq29mZnNldF9sZWZ05aZtYXN0ZXIApWRlbGF5wqxvZmZzZXRfcmlnaHQvqm1vZGlmaWVyXzgAqHlhd19tb2RlAadkZWxheV80AadkZWxheV81BadkZWxheV82A6htb2RpZmllcqZDZW50ZXKnZGVsYXlfOAKvbW9kaWZpZXJfb2Zmc2V0+rBtb2RpZmllcl9vcHRpb25zgqdzbGlkZXJzA6lyYW5kb21pemXDsnRpY2tiYXNlX3JuZG1fdHlwZadEZWZhdWx0p2RlbGF5XzEGp2RlbGF5XzIMp2RlbGF5XzMUqnRpY2tiYXNlXzYQqnRpY2tiYXNlXzIWqnRpY2tiYXNlXzgQqnlhd19vZmZzZXQJqnRpY2tiYXNlXzMQqnRpY2tiYXNlXzUPrGJvZHlfb3B0aW9uc4+sbGltaXRfdGlja19yOrB0eXBlX3RpY2tzX3ZhbHVlBLF0eXBlX3JhbmRvbV92YWx1ZQSqbGltaXRfdHlwZaZTdGF0aWOoaW52ZXJ0ZXLCpm1hc3RlcgGsZnJlZXN0YW5kaW5nqERpc2FibGVkqWxpbWl0X21pbjqpbGltaXRfbWF4OqZqaXR0ZXLDpHR5cGWmU3RhdGljrGxpbWl0X3RpbWluZw6qbGVmdF9saW1pdDqsbGltaXRfdGlja19sHKtyaWdodF9saW1pdDqqdGlja2Jhc2VfNA+kYm9kecOodGlja2Jhc2WpTmV2ZXJsb3Nlqm1vZGlmaWVyXzHQvKp0aWNrYmFzZV8xAqdkZWxheV83ArJ0aWNrYmFzZV9yYW5kb21pemXDqm1vZGlmaWVyXzLQu5LeACeudGlja2Jhc2VfY2hva2UQqnRpY2tiYXNlXzcQrXRpY2tiYXNlX3JuZG0Pqm1vZGlmaWVyXzMAr3RpY2tiYXNlX3JuZG1fMhCwdGlja2Jhc2Vfc2xpZGVycwOqbW9kaWZpZXJfNACqbW9kaWZpZXJfNQCqbW9kaWZpZXJfNgCqbW9kaWZpZXJfNwCueWF3X29wdGlvbnNfZXiFrWRlbGF5X3NsaWRlcnMFq29mZnNldF9sZWZ0AKZtYXN0ZXIApWRlbGF5wqxvZmZzZXRfcmlnaHQAqm1vZGlmaWVyXzgAqHlhd19tb2RlAadkZWxheV80AqdkZWxheV81AqdkZWxheV82Aqhtb2RpZmllcqhEaXNhYmxlZKdkZWxheV84Aq9tb2RpZmllcl9vZmZzZXT/sG1vZGlmaWVyX29wdGlvbnOCp3NsaWRlcnMFqXJhbmRvbWl6ZcKydGlja2Jhc2Vfcm5kbV90eXBlp0RlZmF1bHSnZGVsYXlfMRCnZGVsYXlfMgenZGVsYXlfMwKqdGlja2Jhc2VfNg+qdGlja2Jhc2VfMhCqdGlja2Jhc2VfOA+qeWF3X29mZnNldAOqdGlja2Jhc2VfMw+qdGlja2Jhc2VfNRCsYm9keV9vcHRpb25zj6xsaW1pdF90aWNrX3I6sHR5cGVfdGlja3NfdmFsdWUEsXR5cGVfcmFuZG9tX3ZhbHVlBKpsaW1pdF90eXBlplN0YXRpY6hpbnZlcnRlcsKmbWFzdGVyAKxmcmVlc3RhbmRpbmenRGVmYXVsdKlsaW1pdF9taW4AqWxpbWl0X21heDymaml0dGVyw6R0eXBlplN0YXRpY6xsaW1pdF90aW1pbmcCqmxlZnRfbGltaXQBrGxpbWl0X3RpY2tfbDqrcmlnaHRfbGltaXQBqnRpY2tiYXNlXzQQpGJvZHnDqHRpY2tiYXNlqU5ldmVybG9zZaptb2RpZmllcl8xBKp0aWNrYmFzZV8xD6dkZWxheV83ArJ0aWNrYmFzZV9yYW5kb21pemXDqm1vZGlmaWVyXzL83gAnrnRpY2tiYXNlX2Nob2tlEKp0aWNrYmFzZV83EK10aWNrYmFzZV9ybmRtD6ptb2RpZmllcl8zAK90aWNrYmFzZV9ybmRtXzIQsHRpY2tiYXNlX3NsaWRlcnMDqm1vZGlmaWVyXzQAqm1vZGlmaWVyXzUAqm1vZGlmaWVyXzYAqm1vZGlmaWVyXzcArnlhd19vcHRpb25zX2V4ha1kZWxheV9zbGlkZXJzBatvZmZzZXRfbGVmdACmbWFzdGVyAKVkZWxhecKsb2Zmc2V0X3JpZ2h0AKptb2RpZmllcl84AKh5YXdfbW9kZQKnZGVsYXlfNAKnZGVsYXlfNQKnZGVsYXlfNgKobW9kaWZpZXKoRGlzYWJsZWSnZGVsYXlfOAKvbW9kaWZpZXJfb2Zmc2V0/7Btb2RpZmllcl9vcHRpb25zgqdzbGlkZXJzBalyYW5kb21pemXCsnRpY2tiYXNlX3JuZG1fdHlwZadEZWZhdWx0p2RlbGF5XzEQp2RlbGF5XzIHp2RlbGF5XzMCqnRpY2tiYXNlXzYPqnRpY2tiYXNlXzIQqnRpY2tiYXNlXzgPqnlhd19vZmZzZXQAqnRpY2tiYXNlXzMPqnRpY2tiYXNlXzUQrGJvZHlfb3B0aW9uc4+sbGltaXRfdGlja19yOrB0eXBlX3RpY2tzX3ZhbHVlBLF0eXBlX3JhbmRvbV92YWx1ZQSqbGltaXRfdHlwZaZTdGF0aWOoaW52ZXJ0ZXLCpm1hc3RlcgCsZnJlZXN0YW5kaW5np0RlZmF1bHSpbGltaXRfbWluAKlsaW1pdF9tYXg8pmppdHRlcsOkdHlwZaZTdGF0aWOsbGltaXRfdGltaW5nAqpsZWZ0X2xpbWl0PKxsaW1pdF90aWNrX2w6q3JpZ2h0X2xpbWl0PKp0aWNrYmFzZV80D6Rib2R5w6h0aWNrYmFzZalOZXZlcmxvc2WqbW9kaWZpZXJfMQSqdGlja2Jhc2VfMQ+nZGVsYXlfNwKydGlja2Jhc2VfcmFuZG9taXplw6ptb2RpZmllcl8y/JLeACeudGlja2Jhc2VfY2hva2UQqnRpY2tiYXNlXzcPrXRpY2tiYXNlX3JuZG0Pqm1vZGlmaWVyXzMAr3RpY2tiYXNlX3JuZG1fMhCwdGlja2Jhc2Vfc2xpZGVycwOqbW9kaWZpZXJfNACqbW9kaWZpZXJfNQCqbW9kaWZpZXJfNgCqbW9kaWZpZXJfNwCueWF3X29wdGlvbnNfZXiFrWRlbGF5X3NsaWRlcnMDq29mZnNldF9sZWZ0AKZtYXN0ZXIApWRlbGF5wqxvZmZzZXRfcmlnaHQAqm1vZGlmaWVyXzgAqHlhd19tb2RlAadkZWxheV80AqdkZWxheV81AqdkZWxheV82Aqhtb2RpZmllcqhEaXNhYmxlZKdkZWxheV84Aq9tb2RpZmllcl9vZmZzZXQAsG1vZGlmaWVyX29wdGlvbnOCp3NsaWRlcnMDqXJhbmRvbWl6ZcKydGlja2Jhc2Vfcm5kbV90eXBlp0RlZmF1bHSnZGVsYXlfMQKnZGVsYXlfMhSnZGVsYXlfMwKqdGlja2Jhc2VfNhCqdGlja2Jhc2VfMhCqdGlja2Jhc2VfOBCqeWF3X29mZnNldACqdGlja2Jhc2VfMw+qdGlja2Jhc2VfNQ+sYm9keV9vcHRpb25zj6xsaW1pdF90aWNrX3I6sHR5cGVfdGlja3NfdmFsdWUEsXR5cGVfcmFuZG9tX3ZhbHVlBKpsaW1pdF90eXBlplN0YXRpY6hpbnZlcnRlcsKmbWFzdGVyAaxmcmVlc3RhbmRpbmenRGVmYXVsdKlsaW1pdF9taW46qWxpbWl0X21heDqmaml0dGVyw6R0eXBlplN0YXRpY6xsaW1pdF90aW1pbmcCqmxlZnRfbGltaXQ8rGxpbWl0X3RpY2tfbDqrcmlnaHRfbGltaXQ8qnRpY2tiYXNlXzQPpGJvZHnDqHRpY2tiYXNlqU5ldmVybG9zZaptb2RpZmllcl8xAKp0aWNrYmFzZV8xD6dkZWxheV83ArJ0aWNrYmFzZV9yYW5kb21pemXDqm1vZGlmaWVyXzIA3gAnrnRpY2tiYXNlX2Nob2tlEKp0aWNrYmFzZV83D610aWNrYmFzZV9ybmRtD6ptb2RpZmllcl8zAK90aWNrYmFzZV9ybmRtXzIQsHRpY2tiYXNlX3NsaWRlcnMDqm1vZGlmaWVyXzQAqm1vZGlmaWVyXzUAqm1vZGlmaWVyXzYAqm1vZGlmaWVyXzcArnlhd19vcHRpb25zX2V4ha1kZWxheV9zbGlkZXJzA6tvZmZzZXRfbGVmdACmbWFzdGVyAKVkZWxhecKsb2Zmc2V0X3JpZ2h0AKptb2RpZmllcl84AKh5YXdfbW9kZQGnZGVsYXlfNAKnZGVsYXlfNQKnZGVsYXlfNgKobW9kaWZpZXKoRGlzYWJsZWSnZGVsYXlfOAKvbW9kaWZpZXJfb2Zmc2V0ALBtb2RpZmllcl9vcHRpb25zgqdzbGlkZXJzA6lyYW5kb21pemXCsnRpY2tiYXNlX3JuZG1fdHlwZadEZWZhdWx0p2RlbGF5XzECp2RlbGF5XzIUp2RlbGF5XzMCqnRpY2tiYXNlXzYPqnRpY2tiYXNlXzIQqnRpY2tiYXNlXzgPqnlhd19vZmZzZXQAqnRpY2tiYXNlXzMPqnRpY2tiYXNlXzUPrGJvZHlfb3B0aW9uc4+sbGltaXRfdGlja19yOrB0eXBlX3RpY2tzX3ZhbHVlBLF0eXBlX3JhbmRvbV92YWx1ZQSqbGltaXRfdHlwZaZTdGF0aWOoaW52ZXJ0ZXLCpm1hc3RlcgGsZnJlZXN0YW5kaW5np0RlZmF1bHSpbGltaXRfbWluOqlsaW1pdF9tYXg6pmppdHRlcsOkdHlwZaZTdGF0aWOsbGltaXRfdGltaW5nAqpsZWZ0X2xpbWl0PKxsaW1pdF90aWNrX2w6q3JpZ2h0X2xpbWl0PKp0aWNrYmFzZV80D6Rib2R5w6h0aWNrYmFzZalOZXZlcmxvc2WqbW9kaWZpZXJfMQCqdGlja2Jhc2VfMQ+nZGVsYXlfNwKydGlja2Jhc2VfcmFuZG9taXplw6ptb2RpZmllcl8yAN4AJ6l2aWV3bW9kZWyIpmF4aXNfegKpY3Njb19yb2xswqltYWluX2hhbmSkTGVmdKpyaWdodF9oYW5kwqZheGlzX3jsqWxlZnRfaGFuZMKmYXhpc1958KNmb3ZCrHNjcmVlbl9jb2xvcqkjQkY0NzQ3Rkavc2NyZWVuX2R1cmF0aW9uB6t3b3JsZF9jb2xvcpOmU2ltcGxlqSNCRjQ3NDdGRqF+rndvcmxkX2R1cmF0aW9uCqt3YWxraW5nX2Rpcgqtd2Fsa2luZ19kaXJfMgC3a2VlcF9tb2RlbF90cmFuc3BhcmVuY3nDqmxvZ19ldmVudHOFpnByZWZpeKJucK1wcmVmaXhfYWNjZW50qSNGRkZGRkZGRqxkYW1hZ2VfZGVhbHTDqXB1cmNoYXNlc8OrbWFpbl9hY2NlbnSpI0ZGRkZGRkZGrWludGVycG9sYXRpbmcOp2xlYW5pbmcyp2ZhbGxpbmcAsH5jdXN0b21fZmFrZWR1Y2uBpXNjYWxlzJaoY2xhbl90YWfCp3dhbGtpbmcCs2NsaWVudHNpZGVfbmlja25hbWXCqmVhcnRocXVha2XCrm5vX2ZhbGxfZGFtYWdlw7xhbGxvd19sZWFuaW5nX3doaWxlX3N0YW5kaW5nwqxjdXN0b21fc2NvcGXDtH5jbGllbnRzaWRlX25pY2tuYW1lgaVpbnB1dKhsYWdzaWdodLJ1bmxvY2tfZmFrZWxhdGVuY3nDrWFycm93c19hY2NlbnSpI0UzQjdEOUU0sGZvcmNlX3RlYW1haW1ib3TCq2Fycm93c19mb250pUxhcmdls2ZyZWV6ZXRpbWVfZmFrZWR1Y2vDrmFycm93c19mb3J3YXJkoV6vY3VzdG9tX2Zha2VkdWNrw61+Y3VzdG9tX3Njb3BlhaRzaXplzQEso2dhcAqrZWRnZV9hY2NlbnSpI0ZGRkZGRjAwp3JvdGF0ZWTCq21haW5fYWNjZW50qSNGRkZGRkY4RrBkYW1hZ2VfaW5kaWNhdG9yw6thcnJvd3NfbGVmdKE8qmhpdG1hcmtlcnOTqVNjcmVlbiAyRKhXb3JsZCAzRKF+q2FzcGVjdHJhdGlvgaVzY2FsZX2sYXJyb3dzX3JpZ2h0oT6tbWFudWFsX2Fycm93c8OmYWRkb25zlrREaXNhYmxlIGZvb3Qgc2hhZG93c7pEaXNhYmxlIHVzZSBvcGVucyBidXkgbWVudbxDbGVhciBjb25zb2xlIG9uIHJvdW5kIHN0YXJ0rVByb3BlciBza3lib3i3RGlzYWJsZSByYWdkb2xsIHBoeXNpY3OhfqtmYXN0X2xhZGRlcsO4fmtlZXBfbW9kZWxfdHJhbnNwYXJlbmN5gaVzY2FsZQqmc2t5Ym94pU5pZ2h0";
        end;
        if not self.database[pui.string("\v\226\128\162  \rDelayed  \a{Small Text}(Empty!)")] or #self.database == 0 then
            self.database[pui.string("\v\226\128\162  \rDelayed  \a{Small Text}(Empty!)")] = "";
        end;
        if not self.database[pui.string("\v\226\128\162  \rAggressive")] or #self.database == 0 then
            self.database[pui.string("\v\226\128\162  \rAggressive")] = "lIa0cHJvZ3Jlc3NfdmVyc2lvbl9iYXIBrHByZXNldF9pbnB1dKdTbmFwcGVyrmFjdGl2ZV9zY3JpcHRzAaVhYm91dAKxd2F0ZXJtYXJrX29wdGlvbnONpXBvc194zQPApXBvc195zQQksGdyYWRpZW50X3JhaW5ib3fCpGZvbnSnRGVmYXVsdK1wcmVmaXhfYWNjZW50qSNDQkNCRjZGRqZtYXN0ZXIArnBvc3RmaXhfYWNjZW50qSNGRkZGRkZGRqttYWluX2FjY2VudKkjRkZGRkZGNUWuZ3JhZGllbnRfc3BlZWQBrGdyYWRpZW50X2h1ZQCzZ3JhZGllbnRfc2F0dXJhdGlvbgClbGFiZWysc25hcHNob3QubWF4r2dyYWRpZW50X3N3aXRjaMKrcHJlc2V0X2xpc3QIi6ZzdGF0ZXMHrGZyZWVzdGFuZGluZ8KqbWFudWFsX3lhd6hEaXNhYmxlZK5mb3JjZV9icmVha19sY5fZJQd7TGluayBBY3RpdmV975WUICAgICAHREVGQVVMVFNsb3dpbmfZJQd7TGluayBBY3RpdmV974aTICAgB0RFRkFVTFRDcm91Y2hpbmfZJQd7TGluayBBY3RpdmV97ouOICAgIAdERUZBVUxUU25lYWtpbmfZKAd7TGluayBBY3RpdmV97pWHICAHREVGQVVMVEFpciBDcm91Y2hpbmfZKAd7TGluayBBY3RpdmV97pOBICAgB0RFRkFVTFRGcmVlc3RhbmRpbmfZIgd7TGluayBBY3RpdmV974G5ICAHREVGQVVMVE1hbnVhbHOhfqlkaXNhYmxlcnORoX6qaGlkZV9zaG90c6hCcmVhayBMQ61vcHRpb25zX3RhYmxli6hmYWtlX2xhZ8KsdHdlYWtzX3JhbmdlzLStZmFrZV9sYWdfdHlwZalBbHdheXMgb26sdHdlYWtzX3NwZWVkAbJ0d2Vha3NfbGVmdF9vZmZzZXTirHR3ZWFrc19waXRjaKhEaXNhYmxlZLN0d2Vha3NfcmlnaHRfb2Zmc2V0HqlzYWZlX2hlYWSU2SYHe0xpbmsgQWN0aXZlfe+GgyAgICAgB0RFRkFVTFRTdGFuZGluZ9laB3tMaW5rIEFjdGl2ZX3vhpMgICAHREVGQVVMVENyb3VjaGluZyAgB3tTbWFsbCBUZXh0fSsgIAd7TGluayBBY3RpdmV97ouOICAHREVGQVVMVFNuZWFraW5n2U0He0xpbmsgQWN0aXZlfe6VhyAgB0RFRkFVTFRBaXIgQ3JvdWNoaW5nICAHe1NtYWxsIFRleHR9KyAgB0RFRkFVTFRLbmlmZS9UYXNlcqF+r3R3ZWFrc195YXdfdHlwZaRTcGlurmF2b2lkX2JhY2tzdGFiw6Z0d2Vha3ORoX6yZGlzYWJsZV9sY19ncmVuYWRlw7RmcmVlc3RhbmRpbmdfYWxsb3dlZMOnYm9keV9mc8OldGVhbXMBmZLeACewbW9kaWZpZXJfb3B0aW9uc4KpcmFuZG9taXplwqdzbGlkZXJzA610aWNrYmFzZV9ybmRtD6ptb2RpZmllcl8xAK90aWNrYmFzZV9ybmRtXzIQsHRpY2tiYXNlX3NsaWRlcnMDqm1vZGlmaWVyXzIAqnRpY2tiYXNlXzEPqm1vZGlmaWVyXzMAqnRpY2tiYXNlXzMQqm1vZGlmaWVyXzQAqnRpY2tiYXNlXzQQqm1vZGlmaWVyXzUAqnRpY2tiYXNlXzUQqnRpY2tiYXNlXzYQqm1vZGlmaWVyXzYAqnRpY2tiYXNlXzcQqnRpY2tiYXNlXzgPqm1vZGlmaWVyXzgAqnRpY2tiYXNlXzIQrnlhd19vcHRpb25zX2V4ha1kZWxheV9zbGlkZXJzAatvZmZzZXRfbGVmdOWlZGVsYXnCrG9mZnNldF9yaWdodCGmbWFzdGVyAKp5YXdfb2Zmc2V0AKRib2R5w650aWNrYmFzZV9jaG9rZRCqbW9kaWZpZXJfNwCydGlja2Jhc2VfcmFuZG9taXplw6h5YXdfbW9kZQGsYm9keV9vcHRpb25zj6ZtYXN0ZXIBrGZyZWVzdGFuZGluZ6hEaXNhYmxlZKlsaW1pdF9taW46pmppdHRlcsOoaW52ZXJ0ZXLCqWxpbWl0X21heDqsbGltaXRfdGltaW5nAaR0eXBlplN0YXRpY6xsaW1pdF90aWNrX2wcrGxpbWl0X3RpY2tfcjqqbGVmdF9saW1pdDywdHlwZV90aWNrc192YWx1ZQSrcmlnaHRfbGltaXQ8sXR5cGVfcmFuZG9tX3ZhbHVlBKpsaW1pdF90eXBlpVRpY2tzqG1vZGlmaWVyqERpc2FibGVkqHRpY2tiYXNlqU5ldmVybG9zZadkZWxheV8xAadkZWxheV8yFKdkZWxheV8zAqdkZWxheV80AqdkZWxheV81AqdkZWxheV82AqdkZWxheV83AqdkZWxheV84Aq9tb2RpZmllcl9vZmZzZXT/snRpY2tiYXNlX3JuZG1fdHlwZadEZWZhdWx03gAnsG1vZGlmaWVyX29wdGlvbnOCqXJhbmRvbWl6ZcKnc2xpZGVycwOtdGlja2Jhc2Vfcm5kbQ+qbW9kaWZpZXJfMQCvdGlja2Jhc2Vfcm5kbV8yELB0aWNrYmFzZV9zbGlkZXJzA6ptb2RpZmllcl8yAKp0aWNrYmFzZV8xD6ptb2RpZmllcl8zAKp0aWNrYmFzZV8zD6ptb2RpZmllcl80AKp0aWNrYmFzZV80D6ptb2RpZmllcl81AKp0aWNrYmFzZV81D6p0aWNrYmFzZV82D6ptb2RpZmllcl82AKp0aWNrYmFzZV83EKp0aWNrYmFzZV84EKptb2RpZmllcl84AKp0aWNrYmFzZV8yEK55YXdfb3B0aW9uc19leIWtZGVsYXlfc2xpZGVycwGrb2Zmc2V0X2xlZnTlpWRlbGF5wqxvZmZzZXRfcmlnaHQhpm1hc3RlcgCqeWF3X29mZnNldACkYm9kecOudGlja2Jhc2VfY2hva2UQqm1vZGlmaWVyXzcAsnRpY2tiYXNlX3JhbmRvbWl6ZcOoeWF3X21vZGUBrGJvZHlfb3B0aW9uc4+mbWFzdGVyAaxmcmVlc3RhbmRpbmeoRGlzYWJsZWSpbGltaXRfbWluOqZqaXR0ZXLDqGludmVydGVywqlsaW1pdF9tYXg6rGxpbWl0X3RpbWluZwGkdHlwZaZTdGF0aWOsbGltaXRfdGlja19sHKxsaW1pdF90aWNrX3I6qmxlZnRfbGltaXQ8sHR5cGVfdGlja3NfdmFsdWUEq3JpZ2h0X2xpbWl0PLF0eXBlX3JhbmRvbV92YWx1ZQSqbGltaXRfdHlwZaVUaWNrc6htb2RpZmllcqhEaXNhYmxlZKh0aWNrYmFzZalOZXZlcmxvc2WnZGVsYXlfMQGnZGVsYXlfMhSnZGVsYXlfMwKnZGVsYXlfNAKnZGVsYXlfNQKnZGVsYXlfNgKnZGVsYXlfNwKnZGVsYXlfOAKvbW9kaWZpZXJfb2Zmc2V0/7J0aWNrYmFzZV9ybmRtX3R5cGWnRGVmYXVsdJLeACewbW9kaWZpZXJfb3B0aW9uc4KpcmFuZG9taXplwqdzbGlkZXJzBa10aWNrYmFzZV9ybmRtD6ptb2RpZmllcl8x/690aWNrYmFzZV9ybmRtXzIQsHRpY2tiYXNlX3NsaWRlcnMDqm1vZGlmaWVyXzL9qnRpY2tiYXNlXzEPqm1vZGlmaWVyXzMAqnRpY2tiYXNlXzMQqm1vZGlmaWVyXzQAqnRpY2tiYXNlXzQQqm1vZGlmaWVyXzUAqnRpY2tiYXNlXzUQqnRpY2tiYXNlXzYPqm1vZGlmaWVyXzYAqnRpY2tiYXNlXzcPqnRpY2tiYXNlXzgQqm1vZGlmaWVyXzgAqnRpY2tiYXNlXzIQrnlhd19vcHRpb25zX2V4ha1kZWxheV9zbGlkZXJzAatvZmZzZXRfbGVmdOClZGVsYXnCrG9mZnNldF9yaWdodCambWFzdGVyAap5YXdfb2Zmc2V0AKRib2R5w650aWNrYmFzZV9jaG9rZRCqbW9kaWZpZXJfNwCydGlja2Jhc2VfcmFuZG9taXplw6h5YXdfbW9kZQGsYm9keV9vcHRpb25zj6ZtYXN0ZXIArGZyZWVzdGFuZGluZ6hEaXNhYmxlZKlsaW1pdF9taW4cpmppdHRlcsOoaW52ZXJ0ZXLCqWxpbWl0X21heDqsbGltaXRfdGltaW5nDqR0eXBlplN0YXRpY6xsaW1pdF90aWNrX2werGxpbWl0X3RpY2tfcjyqbGVmdF9saW1pdDqwdHlwZV90aWNrc192YWx1ZQSrcmlnaHRfbGltaXQ6sXR5cGVfcmFuZG9tX3ZhbHVlBKpsaW1pdF90eXBlpVRpY2tzqG1vZGlmaWVypk9mZnNldKh0aWNrYmFzZalOZXZlcmxvc2WnZGVsYXlfMQKnZGVsYXlfMgSnZGVsYXlfMwGnZGVsYXlfNAKnZGVsYXlfNQKnZGVsYXlfNgKnZGVsYXlfNwKnZGVsYXlfOAKvbW9kaWZpZXJfb2Zmc2V0/7J0aWNrYmFzZV9ybmRtX3R5cGWnRGVmYXVsdN4AJ7Btb2RpZmllcl9vcHRpb25zgqlyYW5kb21pemXCp3NsaWRlcnMFrXRpY2tiYXNlX3JuZG0Pqm1vZGlmaWVyXzH/r3RpY2tiYXNlX3JuZG1fMhCwdGlja2Jhc2Vfc2xpZGVycwOqbW9kaWZpZXJfMv2qdGlja2Jhc2VfMQ+qbW9kaWZpZXJfMwCqdGlja2Jhc2VfMxCqbW9kaWZpZXJfNACqdGlja2Jhc2VfNA+qbW9kaWZpZXJfNQCqdGlja2Jhc2VfNRCqdGlja2Jhc2VfNhCqbW9kaWZpZXJfNgCqdGlja2Jhc2VfNxCqdGlja2Jhc2VfOA+qbW9kaWZpZXJfOACqdGlja2Jhc2VfMhCueWF3X29wdGlvbnNfZXiFrWRlbGF5X3NsaWRlcnMBq29mZnNldF9sZWZ04KVkZWxhecKsb2Zmc2V0X3JpZ2h0JqZtYXN0ZXIBqnlhd19vZmZzZXQApGJvZHnDrnRpY2tiYXNlX2Nob2tlEKptb2RpZmllcl83ALJ0aWNrYmFzZV9yYW5kb21pemXDqHlhd19tb2RlAaxib2R5X29wdGlvbnOPpm1hc3RlcgCsZnJlZXN0YW5kaW5nqERpc2FibGVkqWxpbWl0X21pbhymaml0dGVyw6hpbnZlcnRlcsKpbGltaXRfbWF4OqxsaW1pdF90aW1pbmcOpHR5cGWmU3RhdGljrGxpbWl0X3RpY2tfbB6sbGltaXRfdGlja19yPKpsZWZ0X2xpbWl0OrB0eXBlX3RpY2tzX3ZhbHVlBKtyaWdodF9saW1pdDqxdHlwZV9yYW5kb21fdmFsdWUEqmxpbWl0X3R5cGWlVGlja3OobW9kaWZpZXKmT2Zmc2V0qHRpY2tiYXNlqU5ldmVybG9zZadkZWxheV8xAqdkZWxheV8yBKdkZWxheV8zAadkZWxheV80AqdkZWxheV81AqdkZWxheV82AqdkZWxheV83AqdkZWxheV84Aq9tb2RpZmllcl9vZmZzZXT/snRpY2tiYXNlX3JuZG1fdHlwZadEZWZhdWx0kt4AJ7Btb2RpZmllcl9vcHRpb25zgqlyYW5kb21pemXDp3NsaWRlcnMCrXRpY2tiYXNlX3JuZG0Cqm1vZGlmaWVyXzHQya90aWNrYmFzZV9ybmRtXzIJsHRpY2tiYXNlX3NsaWRlcnMIqm1vZGlmaWVyXzIbqnRpY2tiYXNlXzELqm1vZGlmaWVyXzMAqnRpY2tiYXNlXzMSqm1vZGlmaWVyXzQAqnRpY2tiYXNlXzQCqm1vZGlmaWVyXzUAqnRpY2tiYXNlXzUJqnRpY2tiYXNlXzYQqm1vZGlmaWVyXzYAqnRpY2tiYXNlXzcGqnRpY2tiYXNlXzgLqm1vZGlmaWVyXzgAqnRpY2tiYXNlXzIPrnlhd19vcHRpb25zX2V4ha1kZWxheV9zbGlkZXJzAatvZmZzZXRfbGVmdNDapWRlbGF5w6xvZmZzZXRfcmlnaHQspm1hc3RlcgGqeWF3X29mZnNldACkYm9kecOudGlja2Jhc2VfY2hva2UQqm1vZGlmaWVyXzcAsnRpY2tiYXNlX3JhbmRvbWl6ZcOoeWF3X21vZGUBrGJvZHlfb3B0aW9uc4+mbWFzdGVyAaxmcmVlc3RhbmRpbmeoRGlzYWJsZWSpbGltaXRfbWluOqZqaXR0ZXLDqGludmVydGVywqlsaW1pdF9tYXg6rGxpbWl0X3RpbWluZwmkdHlwZaVUaWNrc6xsaW1pdF90aWNrX2wirGxpbWl0X3RpY2tfcjqqbGVmdF9saW1pdDqwdHlwZV90aWNrc192YWx1ZQarcmlnaHRfbGltaXQ6sXR5cGVfcmFuZG9tX3ZhbHVlBqpsaW1pdF90eXBlpVRpY2tzqG1vZGlmaWVypTMtV2F5qHRpY2tiYXNlpk55YW56YadkZWxheV8xC6dkZWxheV8yFKdkZWxheV8zAqdkZWxheV80AqdkZWxheV81AqdkZWxheV82AqdkZWxheV83AqdkZWxheV84Aq9tb2RpZmllcl9vZmZzZXQBsnRpY2tiYXNlX3JuZG1fdHlwZadEZWZhdWx03gAnsG1vZGlmaWVyX29wdGlvbnOCqXJhbmRvbWl6ZcOnc2xpZGVycwKtdGlja2Jhc2Vfcm5kbQKqbW9kaWZpZXJfMdDJr3RpY2tiYXNlX3JuZG1fMgmwdGlja2Jhc2Vfc2xpZGVycwOqbW9kaWZpZXJfMhuqdGlja2Jhc2VfMQ+qbW9kaWZpZXJfMwCqdGlja2Jhc2VfMxCqbW9kaWZpZXJfNACqdGlja2Jhc2VfNA+qbW9kaWZpZXJfNQCqdGlja2Jhc2VfNQ+qdGlja2Jhc2VfNg+qbW9kaWZpZXJfNgCqdGlja2Jhc2VfNw+qdGlja2Jhc2VfOBCqbW9kaWZpZXJfOACqdGlja2Jhc2VfMhCueWF3X29wdGlvbnNfZXiFrWRlbGF5X3NsaWRlcnMBq29mZnNldF9sZWZ00NqlZGVsYXnDrG9mZnNldF9yaWdodCymbWFzdGVyAap5YXdfb2Zmc2V0AKRib2R5w650aWNrYmFzZV9jaG9rZRCqbW9kaWZpZXJfNwCydGlja2Jhc2VfcmFuZG9taXplw6h5YXdfbW9kZQGsYm9keV9vcHRpb25zj6ZtYXN0ZXIBrGZyZWVzdGFuZGluZ6hEaXNhYmxlZKlsaW1pdF9taW46pmppdHRlcsOoaW52ZXJ0ZXLCqWxpbWl0X21heDqsbGltaXRfdGltaW5nCaR0eXBlpVRpY2tzrGxpbWl0X3RpY2tfbCKsbGltaXRfdGlja19yOqpsZWZ0X2xpbWl0OrB0eXBlX3RpY2tzX3ZhbHVlBqtyaWdodF9saW1pdDqxdHlwZV9yYW5kb21fdmFsdWUGqmxpbWl0X3R5cGWlVGlja3OobW9kaWZpZXKlMy1XYXmodGlja2Jhc2WmTnlhbnphp2RlbGF5XzELp2RlbGF5XzIUp2RlbGF5XzMCp2RlbGF5XzQCp2RlbGF5XzUCp2RlbGF5XzYCp2RlbGF5XzcCp2RlbGF5XzgCr21vZGlmaWVyX29mZnNldAGydGlja2Jhc2Vfcm5kbV90eXBlp0RlZmF1bHSS3gAnsG1vZGlmaWVyX29wdGlvbnOCqXJhbmRvbWl6ZcKnc2xpZGVycwKtdGlja2Jhc2Vfcm5kbQKqbW9kaWZpZXJfMdDOr3RpY2tiYXNlX3JuZG1fMhawdGlja2Jhc2Vfc2xpZGVycwaqbW9kaWZpZXJfMuqqdGlja2Jhc2VfMQOqbW9kaWZpZXJfM+yqdGlja2Jhc2VfMw+qbW9kaWZpZXJfNOSqdGlja2Jhc2VfNAKqbW9kaWZpZXJfNfyqdGlja2Jhc2VfNQSqdGlja2Jhc2VfNgeqbW9kaWZpZXJfNhCqdGlja2Jhc2VfNwiqdGlja2Jhc2VfOAeqbW9kaWZpZXJfOOqqdGlja2Jhc2VfMgKueWF3X29wdGlvbnNfZXiFrWRlbGF5X3NsaWRlcnMGq29mZnNldF9sZWZ05aVkZWxhecKsb2Zmc2V0X3JpZ2h0I6ZtYXN0ZXIAqnlhd19vZmZzZXQApGJvZHnDrnRpY2tiYXNlX2Nob2tlEKptb2RpZmllcl83LLJ0aWNrYmFzZV9yYW5kb21pemXDqHlhd19tb2RlAqxib2R5X29wdGlvbnOPpm1hc3RlcgGsZnJlZXN0YW5kaW5nqERpc2FibGVkqWxpbWl0X21pbjCmaml0dGVyw6hpbnZlcnRlcsKpbGltaXRfbWF4OqxsaW1pdF90aW1pbmcBpHR5cGWmU3RhdGljrGxpbWl0X3RpY2tfbDCsbGltaXRfdGlja19yPKpsZWZ0X2xpbWl0ALB0eXBlX3RpY2tzX3ZhbHVlEKtyaWdodF9saW1pdACxdHlwZV9yYW5kb21fdmFsdWUQqmxpbWl0X3R5cGWlVGlja3OobW9kaWZpZXKkU3Bpbqh0aWNrYmFzZalOZXZlcmxvc2WnZGVsYXlfMQWnZGVsYXlfMgqnZGVsYXlfMwinZGVsYXlfNA6nZGVsYXlfNQqnZGVsYXlfNgynZGVsYXlfNwKnZGVsYXlfOAKvbW9kaWZpZXJfb2Zmc2V0/7J0aWNrYmFzZV9ybmRtX3R5cGWkV2F5c94AJ7Btb2RpZmllcl9vcHRpb25zgqlyYW5kb21pemXCp3NsaWRlcnMCrXRpY2tiYXNlX3JuZG0Cqm1vZGlmaWVyXzHQzq90aWNrYmFzZV9ybmRtXzIWsHRpY2tiYXNlX3NsaWRlcnMGqm1vZGlmaWVyXzLqqnRpY2tiYXNlXzEDqm1vZGlmaWVyXzPsqnRpY2tiYXNlXzMPqm1vZGlmaWVyXzTkqnRpY2tiYXNlXzQCqm1vZGlmaWVyXzX8qnRpY2tiYXNlXzUEqnRpY2tiYXNlXzYHqm1vZGlmaWVyXzYQqnRpY2tiYXNlXzcPqnRpY2tiYXNlXzgPqm1vZGlmaWVyXzjqqnRpY2tiYXNlXzICrnlhd19vcHRpb25zX2V4ha1kZWxheV9zbGlkZXJzBqtvZmZzZXRfbGVmdOylZGVsYXnCrG9mZnNldF9yaWdodCOmbWFzdGVyAKp5YXdfb2Zmc2V0AKRib2R5w650aWNrYmFzZV9jaG9rZRCqbW9kaWZpZXJfNyyydGlja2Jhc2VfcmFuZG9taXplw6h5YXdfbW9kZQKsYm9keV9vcHRpb25zj6ZtYXN0ZXIBrGZyZWVzdGFuZGluZ6hEaXNhYmxlZKlsaW1pdF9taW4wpmppdHRlcsOoaW52ZXJ0ZXLCqWxpbWl0X21heDqsbGltaXRfdGltaW5nAaR0eXBlplN0YXRpY6xsaW1pdF90aWNrX2wwrGxpbWl0X3RpY2tfcjyqbGVmdF9saW1pdACwdHlwZV90aWNrc192YWx1ZRCrcmlnaHRfbGltaXQAsXR5cGVfcmFuZG9tX3ZhbHVlEKpsaW1pdF90eXBlpVRpY2tzqG1vZGlmaWVypFNwaW6odGlja2Jhc2WpTmV2ZXJsb3Nlp2RlbGF5XzEFp2RlbGF5XzIKp2RlbGF5XzMIp2RlbGF5XzQOp2RlbGF5XzUKp2RlbGF5XzYMp2RlbGF5XzcCp2RlbGF5XzgCr21vZGlmaWVyX29mZnNldP+ydGlja2Jhc2Vfcm5kbV90eXBlpFdheXOS3gAnsG1vZGlmaWVyX29wdGlvbnOCqXJhbmRvbWl6ZcOnc2xpZGVycwatdGlja2Jhc2Vfcm5kbQKqbW9kaWZpZXJfMfuvdGlja2Jhc2Vfcm5kbV8yFrB0aWNrYmFzZV9zbGlkZXJzBqptb2RpZmllcl8yBap0aWNrYmFzZV8xD6ptb2RpZmllcl8z/qp0aWNrYmFzZV8zAqptb2RpZmllcl80/6p0aWNrYmFzZV80BKptb2RpZmllcl81Aqp0aWNrYmFzZV81Dqp0aWNrYmFzZV82D6ptb2RpZmllcl82+ap0aWNrYmFzZV83Dap0aWNrYmFzZV84Cqptb2RpZmllcl84AKp0aWNrYmFzZV8yAq55YXdfb3B0aW9uc19leIWtZGVsYXlfc2xpZGVycwGrb2Zmc2V0X2xlZnTlpWRlbGF5wqxvZmZzZXRfcmlnaHQjpm1hc3RlcgCqeWF3X29mZnNldACkYm9kecOudGlja2Jhc2VfY2hva2UQqm1vZGlmaWVyXzcAsnRpY2tiYXNlX3JhbmRvbWl6ZcOoeWF3X21vZGUCrGJvZHlfb3B0aW9uc4+mbWFzdGVyAaxmcmVlc3RhbmRpbmeoRGlzYWJsZWSpbGltaXRfbWluOqZqaXR0ZXLDqGludmVydGVywqlsaW1pdF9tYXg6rGxpbWl0X3RpbWluZwSkdHlwZaZTdGF0aWOsbGltaXRfdGlja19sHKxsaW1pdF90aWNrX3I6qmxlZnRfbGltaXQ7sHR5cGVfdGlja3NfdmFsdWUQq3JpZ2h0X2xpbWl0O7F0eXBlX3JhbmRvbV92YWx1ZRCqbGltaXRfdHlwZaVUaWNrc6htb2RpZmllcqRTcGluqHRpY2tiYXNlqU5ldmVybG9zZadkZWxheV8xBKdkZWxheV8yA6dkZWxheV8zAadkZWxheV80CKdkZWxheV81DadkZWxheV82E6dkZWxheV83AqdkZWxheV84Aq9tb2RpZmllcl9vZmZzZXQFsnRpY2tiYXNlX3JuZG1fdHlwZaRXYXlz3gAnsG1vZGlmaWVyX29wdGlvbnOCqXJhbmRvbWl6ZcOnc2xpZGVycwatdGlja2Jhc2Vfcm5kbQKqbW9kaWZpZXJfMfuvdGlja2Jhc2Vfcm5kbV8yFrB0aWNrYmFzZV9zbGlkZXJzB6ptb2RpZmllcl8yBap0aWNrYmFzZV8xD6ptb2RpZmllcl8z/qp0aWNrYmFzZV8zAqptb2RpZmllcl80/6p0aWNrYmFzZV80BKptb2RpZmllcl81Aqp0aWNrYmFzZV81Dqp0aWNrYmFzZV82C6ptb2RpZmllcl82+ap0aWNrYmFzZV83A6p0aWNrYmFzZV84D6ptb2RpZmllcl84AKp0aWNrYmFzZV8yAq55YXdfb3B0aW9uc19leIWtZGVsYXlfc2xpZGVycwGrb2Zmc2V0X2xlZnTlpWRlbGF5wqxvZmZzZXRfcmlnaHQjpm1hc3RlcgCqeWF3X29mZnNldACkYm9kecOudGlja2Jhc2VfY2hva2UQqm1vZGlmaWVyXzcAsnRpY2tiYXNlX3JhbmRvbWl6ZcOoeWF3X21vZGUCrGJvZHlfb3B0aW9uc4+mbWFzdGVyAaxmcmVlc3RhbmRpbmeoRGlzYWJsZWSpbGltaXRfbWluOqZqaXR0ZXLDqGludmVydGVywqlsaW1pdF9tYXg6rGxpbWl0X3RpbWluZwSkdHlwZaZTdGF0aWOsbGltaXRfdGlja19sHKxsaW1pdF90aWNrX3I6qmxlZnRfbGltaXQ7sHR5cGVfdGlja3NfdmFsdWUQq3JpZ2h0X2xpbWl0O7F0eXBlX3JhbmRvbV92YWx1ZRCqbGltaXRfdHlwZaVUaWNrc6htb2RpZmllcqRTcGluqHRpY2tiYXNlqU5ldmVybG9zZadkZWxheV8xBKdkZWxheV8yA6dkZWxheV8zAadkZWxheV80CKdkZWxheV81DadkZWxheV82E6dkZWxheV83AqdkZWxheV84Aq9tb2RpZmllcl9vZmZzZXQFsnRpY2tiYXNlX3JuZG1fdHlwZaRXYXlzkt4AJ7Btb2RpZmllcl9vcHRpb25zgqlyYW5kb21pemXCp3NsaWRlcnMDrXRpY2tiYXNlX3JuZG0Cqm1vZGlmaWVyXzEAr3RpY2tiYXNlX3JuZG1fMhCwdGlja2Jhc2Vfc2xpZGVycwaqbW9kaWZpZXJfMgCqdGlja2Jhc2VfMQ+qbW9kaWZpZXJfMwCqdGlja2Jhc2VfMwKqbW9kaWZpZXJfNACqdGlja2Jhc2VfNAOqbW9kaWZpZXJfNQCqdGlja2Jhc2VfNQWqdGlja2Jhc2VfNg6qbW9kaWZpZXJfNgCqdGlja2Jhc2VfNwWqdGlja2Jhc2VfOAKqbW9kaWZpZXJfOACqdGlja2Jhc2VfMgeueWF3X29wdGlvbnNfZXiFrWRlbGF5X3NsaWRlcnMBq29mZnNldF9sZWZ0AKVkZWxhecOsb2Zmc2V0X3JpZ2h0AKZtYXN0ZXIBqnlhd19vZmZzZXQApGJvZHnDrnRpY2tiYXNlX2Nob2tlEKptb2RpZmllcl83ALJ0aWNrYmFzZV9yYW5kb21pemXDqHlhd19tb2RlAaxib2R5X29wdGlvbnOPpm1hc3RlcgGsZnJlZXN0YW5kaW5np0RlZmF1bHSpbGltaXRfbWluHKZqaXR0ZXLDqGludmVydGVywqlsaW1pdF9tYXg6rGxpbWl0X3RpbWluZwKkdHlwZaZTdGF0aWOsbGltaXRfdGlja19sOqxsaW1pdF90aWNrX3I8qmxlZnRfbGltaXQ8sHR5cGVfdGlja3NfdmFsdWUQq3JpZ2h0X2xpbWl0PLF0eXBlX3JhbmRvbV92YWx1ZRCqbGltaXRfdHlwZaVUaWNrc6htb2RpZmllcqhEaXNhYmxlZKh0aWNrYmFzZalOZXZlcmxvc2WnZGVsYXlfMQKnZGVsYXlfMhSnZGVsYXlfMwKnZGVsYXlfNAOnZGVsYXlfNQqnZGVsYXlfNgWnZGVsYXlfNwKnZGVsYXlfOAKvbW9kaWZpZXJfb2Zmc2V0/7J0aWNrYmFzZV9ybmRtX3R5cGWkV2F5c94AJ7Btb2RpZmllcl9vcHRpb25zgqlyYW5kb21pemXCp3NsaWRlcnMDrXRpY2tiYXNlX3JuZG0Cqm1vZGlmaWVyXzEAr3RpY2tiYXNlX3JuZG1fMhawdGlja2Jhc2Vfc2xpZGVycwOqbW9kaWZpZXJfMgCqdGlja2Jhc2VfMQKqbW9kaWZpZXJfMwCqdGlja2Jhc2VfMw+qbW9kaWZpZXJfNACqdGlja2Jhc2VfNBCqbW9kaWZpZXJfNQCqdGlja2Jhc2VfNRCqdGlja2Jhc2VfNg+qbW9kaWZpZXJfNgCqdGlja2Jhc2VfNxCqdGlja2Jhc2VfOA+qbW9kaWZpZXJfOACqdGlja2Jhc2VfMhaueWF3X29wdGlvbnNfZXiFrWRlbGF5X3NsaWRlcnMBq29mZnNldF9sZWZ0AKVkZWxhecOsb2Zmc2V0X3JpZ2h0AKZtYXN0ZXIBqnlhd19vZmZzZXQApGJvZHnDrnRpY2tiYXNlX2Nob2tlEKptb2RpZmllcl83ALJ0aWNrYmFzZV9yYW5kb21pemXDqHlhd19tb2RlAaxib2R5X29wdGlvbnOPpm1hc3RlcgGsZnJlZXN0YW5kaW5np0RlZmF1bHSpbGltaXRfbWluHKZqaXR0ZXLDqGludmVydGVywqlsaW1pdF9tYXg6rGxpbWl0X3RpbWluZwKkdHlwZaZTdGF0aWOsbGltaXRfdGlja19sOqxsaW1pdF90aWNrX3I8qmxlZnRfbGltaXQ8sHR5cGVfdGlja3NfdmFsdWUQq3JpZ2h0X2xpbWl0PLF0eXBlX3JhbmRvbV92YWx1ZRCqbGltaXRfdHlwZaVUaWNrc6htb2RpZmllcqhEaXNhYmxlZKh0aWNrYmFzZalOZXZlcmxvc2WnZGVsYXlfMQKnZGVsYXlfMhSnZGVsYXlfMwKnZGVsYXlfNAOnZGVsYXlfNQqnZGVsYXlfNgWnZGVsYXlfNwKnZGVsYXlfOAKvbW9kaWZpZXJfb2Zmc2V0/7J0aWNrYmFzZV9ybmRtX3R5cGWnRGVmYXVsdJLeACewbW9kaWZpZXJfb3B0aW9uc4KpcmFuZG9taXplwqdzbGlkZXJzA610aWNrYmFzZV9ybmRtAqptb2RpZmllcl8x/690aWNrYmFzZV9ybmRtXzIQsHRpY2tiYXNlX3NsaWRlcnMDqm1vZGlmaWVyXzIBqnRpY2tiYXNlXzECqm1vZGlmaWVyXzPQz6p0aWNrYmFzZV8zD6ptb2RpZmllcl80+6p0aWNrYmFzZV80EKptb2RpZmllcl81Gqp0aWNrYmFzZV81EKp0aWNrYmFzZV82D6ptb2RpZmllcl82G6p0aWNrYmFzZV83EKp0aWNrYmFzZV84EKptb2RpZmllcl84AKp0aWNrYmFzZV8yFq55YXdfb3B0aW9uc19leIWtZGVsYXlfc2xpZGVycwarb2Zmc2V0X2xlZnTqpWRlbGF5wqxvZmZzZXRfcmlnaHQopm1hc3RlcgCqeWF3X29mZnNldACkYm9kecOudGlja2Jhc2VfY2hva2UQqm1vZGlmaWVyXzcAsnRpY2tiYXNlX3JhbmRvbWl6ZcOoeWF3X21vZGUCrGJvZHlfb3B0aW9uc4+mbWFzdGVyAaxmcmVlc3RhbmRpbmeoRGlzYWJsZWSpbGltaXRfbWluOqZqaXR0ZXLDqGludmVydGVywqlsaW1pdF9tYXg6rGxpbWl0X3RpbWluZwSkdHlwZaZTdGF0aWOsbGltaXRfdGlja19sMKxsaW1pdF90aWNrX3I6qmxlZnRfbGltaXQ8sHR5cGVfdGlja3NfdmFsdWUEq3JpZ2h0X2xpbWl0PLF0eXBlX3JhbmRvbV92YWx1ZQSqbGltaXRfdHlwZaVUaWNrc6htb2RpZmllcqRTcGluqHRpY2tiYXNlqU5ldmVybG9zZadkZWxheV8xAqdkZWxheV8yFKdkZWxheV8zFKdkZWxheV80AadkZWxheV81BadkZWxheV82A6dkZWxheV83AqdkZWxheV84Aq9tb2RpZmllcl9vZmZzZXT7snRpY2tiYXNlX3JuZG1fdHlwZadEZWZhdWx03gAnsG1vZGlmaWVyX29wdGlvbnOCqXJhbmRvbWl6ZcKnc2xpZGVycwOtdGlja2Jhc2Vfcm5kbQKqbW9kaWZpZXJfMf+vdGlja2Jhc2Vfcm5kbV8yFrB0aWNrYmFzZV9zbGlkZXJzA6ptb2RpZmllcl8yAap0aWNrYmFzZV8xAqptb2RpZmllcl8z0M+qdGlja2Jhc2VfMxCqbW9kaWZpZXJfNPuqdGlja2Jhc2VfNA+qbW9kaWZpZXJfNRqqdGlja2Jhc2VfNQ+qdGlja2Jhc2VfNhCqbW9kaWZpZXJfNhuqdGlja2Jhc2VfNxCqdGlja2Jhc2VfOBCqbW9kaWZpZXJfOACqdGlja2Jhc2VfMhaueWF3X29wdGlvbnNfZXiFrWRlbGF5X3NsaWRlcnMGq29mZnNldF9sZWZ06qVkZWxhecKsb2Zmc2V0X3JpZ2h0KKZtYXN0ZXIBqnlhd19vZmZzZXQApGJvZHnDrnRpY2tiYXNlX2Nob2tlEKptb2RpZmllcl83ALJ0aWNrYmFzZV9yYW5kb21pemXDqHlhd19tb2RlAqxib2R5X29wdGlvbnOPpm1hc3RlcgGsZnJlZXN0YW5kaW5nqERpc2FibGVkqWxpbWl0X21pbjqmaml0dGVyw6hpbnZlcnRlcsKpbGltaXRfbWF4OqxsaW1pdF90aW1pbmcCpHR5cGWmU3RhdGljrGxpbWl0X3RpY2tfbBysbGltaXRfdGlja19yOqpsZWZ0X2xpbWl0PLB0eXBlX3RpY2tzX3ZhbHVlBKtyaWdodF9saW1pdDyxdHlwZV9yYW5kb21fdmFsdWUEqmxpbWl0X3R5cGWlVGlja3OobW9kaWZpZXKkU3Bpbqh0aWNrYmFzZalOZXZlcmxvc2WnZGVsYXlfMQKnZGVsYXlfMhSnZGVsYXlfMxSnZGVsYXlfNAGnZGVsYXlfNQWnZGVsYXlfNgOnZGVsYXlfNwKnZGVsYXlfOAKvbW9kaWZpZXJfb2Zmc2V0+7J0aWNrYmFzZV9ybmRtX3R5cGWnRGVmYXVsdJLeACewbW9kaWZpZXJfb3B0aW9uc4KpcmFuZG9taXplwqdzbGlkZXJzBa10aWNrYmFzZV9ybmRtD6ptb2RpZmllcl8xBK90aWNrYmFzZV9ybmRtXzIQsHRpY2tiYXNlX3NsaWRlcnMDqm1vZGlmaWVyXzL8qnRpY2tiYXNlXzEPqm1vZGlmaWVyXzMAqnRpY2tiYXNlXzMPqm1vZGlmaWVyXzQAqnRpY2tiYXNlXzQQqm1vZGlmaWVyXzUAqnRpY2tiYXNlXzUQqnRpY2tiYXNlXzYPqm1vZGlmaWVyXzYAqnRpY2tiYXNlXzcQqnRpY2tiYXNlXzgPqm1vZGlmaWVyXzgAqnRpY2tiYXNlXzIQrnlhd19vcHRpb25zX2V4ha1kZWxheV9zbGlkZXJzBatvZmZzZXRfbGVmdAClZGVsYXnCrG9mZnNldF9yaWdodACmbWFzdGVyAKp5YXdfb2Zmc2V0AKRib2R5w650aWNrYmFzZV9jaG9rZRCqbW9kaWZpZXJfNwCydGlja2Jhc2VfcmFuZG9taXplw6h5YXdfbW9kZQKsYm9keV9vcHRpb25zj6ZtYXN0ZXIArGZyZWVzdGFuZGluZ6dEZWZhdWx0qWxpbWl0X21pbgCmaml0dGVyw6hpbnZlcnRlcsKpbGltaXRfbWF4PKxsaW1pdF90aW1pbmcCpHR5cGWmU3RhdGljrGxpbWl0X3RpY2tfbACsbGltaXRfdGlja19yPKpsZWZ0X2xpbWl0PLB0eXBlX3RpY2tzX3ZhbHVlBKtyaWdodF9saW1pdDyxdHlwZV9yYW5kb21fdmFsdWUEqmxpbWl0X3R5cGWmU3RhdGljqG1vZGlmaWVyqERpc2FibGVkqHRpY2tiYXNlqU5ldmVybG9zZadkZWxheV8xEKdkZWxheV8yB6dkZWxheV8zAqdkZWxheV80AqdkZWxheV81AqdkZWxheV82AqdkZWxheV83AqdkZWxheV84Aq9tb2RpZmllcl9vZmZzZXT/snRpY2tiYXNlX3JuZG1fdHlwZadEZWZhdWx03gAnsG1vZGlmaWVyX29wdGlvbnOCqXJhbmRvbWl6ZcKnc2xpZGVycwWtdGlja2Jhc2Vfcm5kbQ+qbW9kaWZpZXJfMQSvdGlja2Jhc2Vfcm5kbV8yELB0aWNrYmFzZV9zbGlkZXJzA6ptb2RpZmllcl8y/Kp0aWNrYmFzZV8xD6ptb2RpZmllcl8zAKp0aWNrYmFzZV8zD6ptb2RpZmllcl80AKp0aWNrYmFzZV80D6ptb2RpZmllcl81AKp0aWNrYmFzZV81EKp0aWNrYmFzZV82D6ptb2RpZmllcl82AKp0aWNrYmFzZV83EKp0aWNrYmFzZV84D6ptb2RpZmllcl84AKp0aWNrYmFzZV8yEK55YXdfb3B0aW9uc19leIWtZGVsYXlfc2xpZGVycwWrb2Zmc2V0X2xlZnQApWRlbGF5wqxvZmZzZXRfcmlnaHQApm1hc3RlcgCqeWF3X29mZnNldACkYm9kecOudGlja2Jhc2VfY2hva2UQqm1vZGlmaWVyXzcAsnRpY2tiYXNlX3JhbmRvbWl6ZcOoeWF3X21vZGUCrGJvZHlfb3B0aW9uc4+mbWFzdGVyAKxmcmVlc3RhbmRpbmenRGVmYXVsdKlsaW1pdF9taW4ApmppdHRlcsOoaW52ZXJ0ZXLCqWxpbWl0X21heDysbGltaXRfdGltaW5nAqR0eXBlplN0YXRpY6xsaW1pdF90aWNrX2wArGxpbWl0X3RpY2tfcjyqbGVmdF9saW1pdDywdHlwZV90aWNrc192YWx1ZQSrcmlnaHRfbGltaXQ8sXR5cGVfcmFuZG9tX3ZhbHVlBKpsaW1pdF90eXBlplN0YXRpY6htb2RpZmllcqhEaXNhYmxlZKh0aWNrYmFzZalOZXZlcmxvc2WnZGVsYXlfMRCnZGVsYXlfMgenZGVsYXlfMwKnZGVsYXlfNAKnZGVsYXlfNQKnZGVsYXlfNgKnZGVsYXlfNwKnZGVsYXlfOAKvbW9kaWZpZXJfb2Zmc2V0/7J0aWNrYmFzZV9ybmRtX3R5cGWnRGVmYXVsdJLeACewbW9kaWZpZXJfb3B0aW9uc4KpcmFuZG9taXplwqdzbGlkZXJzA610aWNrYmFzZV9ybmRtD6ptb2RpZmllcl8xAK90aWNrYmFzZV9ybmRtXzIQsHRpY2tiYXNlX3NsaWRlcnMDqm1vZGlmaWVyXzIAqnRpY2tiYXNlXzEPqm1vZGlmaWVyXzMAqnRpY2tiYXNlXzMPqm1vZGlmaWVyXzQAqnRpY2tiYXNlXzQPqm1vZGlmaWVyXzUAqnRpY2tiYXNlXzUPqnRpY2tiYXNlXzYQqm1vZGlmaWVyXzYAqnRpY2tiYXNlXzcPqnRpY2tiYXNlXzgQqm1vZGlmaWVyXzgAqnRpY2tiYXNlXzIQrnlhd19vcHRpb25zX2V4ha1kZWxheV9zbGlkZXJzA6tvZmZzZXRfbGVmdAClZGVsYXnCrG9mZnNldF9yaWdodACmbWFzdGVyAKp5YXdfb2Zmc2V0AKRib2R5w650aWNrYmFzZV9jaG9rZRCqbW9kaWZpZXJfNwCydGlja2Jhc2VfcmFuZG9taXplw6h5YXdfbW9kZQGsYm9keV9vcHRpb25zj6ZtYXN0ZXIBrGZyZWVzdGFuZGluZ6dEZWZhdWx0qWxpbWl0X21pbjqmaml0dGVyw6hpbnZlcnRlcsKpbGltaXRfbWF4OqxsaW1pdF90aW1pbmcCpHR5cGWmU3RhdGljrGxpbWl0X3RpY2tfbDqsbGltaXRfdGlja19yOqpsZWZ0X2xpbWl0PLB0eXBlX3RpY2tzX3ZhbHVlBKtyaWdodF9saW1pdDyxdHlwZV9yYW5kb21fdmFsdWUEqmxpbWl0X3R5cGWmU3RhdGljqG1vZGlmaWVyqERpc2FibGVkqHRpY2tiYXNlqU5ldmVybG9zZadkZWxheV8xAqdkZWxheV8yFKdkZWxheV8zAqdkZWxheV80AqdkZWxheV81AqdkZWxheV82AqdkZWxheV83AqdkZWxheV84Aq9tb2RpZmllcl9vZmZzZXQAsnRpY2tiYXNlX3JuZG1fdHlwZadEZWZhdWx03gAnsG1vZGlmaWVyX29wdGlvbnOCqXJhbmRvbWl6ZcKnc2xpZGVycwOtdGlja2Jhc2Vfcm5kbQ+qbW9kaWZpZXJfMQCvdGlja2Jhc2Vfcm5kbV8yELB0aWNrYmFzZV9zbGlkZXJzA6ptb2RpZmllcl8yAKp0aWNrYmFzZV8xD6ptb2RpZmllcl8zAKp0aWNrYmFzZV8zD6ptb2RpZmllcl80AKp0aWNrYmFzZV80D6ptb2RpZmllcl81AKp0aWNrYmFzZV81D6p0aWNrYmFzZV82D6ptb2RpZmllcl82AKp0aWNrYmFzZV83D6p0aWNrYmFzZV84D6ptb2RpZmllcl84AKp0aWNrYmFzZV8yEK55YXdfb3B0aW9uc19leIWtZGVsYXlfc2xpZGVycwOrb2Zmc2V0X2xlZnQApWRlbGF5wqxvZmZzZXRfcmlnaHQApm1hc3RlcgCqeWF3X29mZnNldACkYm9kecOudGlja2Jhc2VfY2hva2UQqm1vZGlmaWVyXzcAsnRpY2tiYXNlX3JhbmRvbWl6ZcOoeWF3X21vZGUBrGJvZHlfb3B0aW9uc4+mbWFzdGVyAaxmcmVlc3RhbmRpbmenRGVmYXVsdKlsaW1pdF9taW46pmppdHRlcsOoaW52ZXJ0ZXLCqWxpbWl0X21heDqsbGltaXRfdGltaW5nAqR0eXBlplN0YXRpY6xsaW1pdF90aWNrX2w6rGxpbWl0X3RpY2tfcjqqbGVmdF9saW1pdDywdHlwZV90aWNrc192YWx1ZQSrcmlnaHRfbGltaXQ8sXR5cGVfcmFuZG9tX3ZhbHVlBKpsaW1pdF90eXBlplN0YXRpY6htb2RpZmllcqhEaXNhYmxlZKh0aWNrYmFzZalOZXZlcmxvc2WnZGVsYXlfMQKnZGVsYXlfMhSnZGVsYXlfMwKnZGVsYXlfNAKnZGVsYXlfNQKnZGVsYXlfNgKnZGVsYXlfNwKnZGVsYXlfOAKvbW9kaWZpZXJfb2Zmc2V0ALJ0aWNrYmFzZV9ybmRtX3R5cGWnRGVmYXVsdN4AJ6xhcnJvd3NfcmlnaHShPql2aWV3bW9kZWyIpmF4aXNfegKpY3Njb19yb2xswqltYWluX2hhbmSkTGVmdKpyaWdodF9oYW5kwqZheGlzX3jsqWxlZnRfaGFuZMKmYXhpc1958KNmb3ZCrHNjcmVlbl9jb2xvcqkjRkZGRkZGRkavc2NyZWVuX2R1cmF0aW9uB6t3b3JsZF9jb2xvcpOmU2ltcGxlqSNGRkZGRkY5QqF+rndvcmxkX2R1cmF0aW9uCqt3YWxraW5nX2RpcjKtd2Fsa2luZ19kaXJfMgCmc2t5Ym94pU5pZ2h0qmxvZ19ldmVudHOFpnByZWZpeKJucKxkYW1hZ2VfZGVhbHTDq21haW5fYWNjZW50qSNGRkZGRkZGRqlwdXJjaGFzZXPDrXByZWZpeF9hY2NlbnSpI0ZGRkZGRkZGrWludGVycG9sYXRpbmcOp2xlYW5pbmcAp2ZhbGxpbmcAqGNsYW5fdGFnwqd3YWxraW5nALNjbGllbnRzaWRlX25pY2tuYW1lwq1+Y3VzdG9tX3Njb3BlhaRzaXplzQEso2dhcAqrZWRnZV9hY2NlbnSpI0ZGRkZGRjAwq21haW5fYWNjZW50qSNGRkZGRkY4Rqdyb3RhdGVkwq5ub19mYWxsX2RhbWFnZcOtbWFudWFsX2Fycm93c8OrZmFzdF9sYWRkZXLDtH5jbGllbnRzaWRlX25pY2tuYW1lgaVpbnB1dKhsYWdzaWdodLJ1bmxvY2tfZmFrZWxhdGVuY3nDsH5jdXN0b21fZmFrZWR1Y2uBpXNjYWxlzJawZm9yY2VfdGVhbWFpbWJvdMK8YWxsb3dfbGVhbmluZ193aGlsZV9zdGFuZGluZ8KzZnJlZXpldGltZV9mYWtlZHVja8OqZWFydGhxdWFrZcKvY3VzdG9tX2Zha2VkdWNrw61hcnJvd3NfYWNjZW50qSNCN0JDRTNFNLBkYW1hZ2VfaW5kaWNhdG9yw6thcnJvd3NfZm9udKVMYXJnZapoaXRtYXJrZXJzk6lTY3JlZW4gMkSoV29ybGQgM0Shfqthc3BlY3RyYXRpb4Glc2NhbGV9rmFycm93c19mb3J3YXJkoV63a2VlcF9tb2RlbF90cmFuc3BhcmVuY3nDpmFkZG9uc5a0RGlzYWJsZSBmb290IHNoYWRvd3O6RGlzYWJsZSB1c2Ugb3BlbnMgYnV5IG1lbnW8Q2xlYXIgY29uc29sZSBvbiByb3VuZCBzdGFydK1Qcm9wZXIgc2t5Ym94t0Rpc2FibGUgcmFnZG9sbCBwaHlzaWNzoX6rYXJyb3dzX2xlZnShPLh+a2VlcF9tb2RlbF90cmFuc3BhcmVuY3mBpXNjYWxlCqxjdXN0b21fc2NvcGXD";
        end;
        self.home.elements.preset_input:set("");
        self:update();
        self.home.elements.preset_buttons.save:set_callback(function()
            self:save();
        end);
        self.home.elements.preset_buttons.load:set_callback(function()
            self:load();
        end);
        self.home.elements.preset_buttons.delete:set_callback(function()
            self:delete();
        end);
        self.home.elements.preset_buttons.export:set_callback(function()
            self:export();
        end);
        self.home.elements.preset_buttons.import:set_callback(function()
            self:import();
        end);
        self.home.elements.preset_buttons.create:set_callback(function()
            self:create();
        end);
        local function sanitize_preset_name(selected_control)
            return (selected_control:gsub("[%z\001-\031]", ""):gsub("{.-}", ""):gsub("[\226\128\162\226\156\166]", ""):match("^%s*(.-)%s*$"):gsub("^DEFAULT", ""):gsub("%(Improving soon%)", ""):gsub("%s*$", ""));
        end;
        self.home.elements.preset_list:set_callback(function(preset_list_control)
            self:disabler();
            cvar.playvol:call("ui\\csgo_ui_contract_type1", 1);
            local selected_index = preset_list_control:get();
            local selected_name = preset_list_control:list()[selected_index];
            if selected_name and selected_name ~= "" and not self:is_separator(selected_name) then
                local clean_name = sanitize_preset_name(selected_name);
                self.home.elements.preset_input:set(clean_name);
            end;
        end);
        local function save_database_on_shutdown()
            db.snapshot555_555 = self.database;
        end;
        events.shutdown(save_database_on_shutdown);
    end, 
    update = function(self)
        local known_presets = {};
        for _, system_preset in ipairs(self.system_presets) do
            known_presets[system_preset] = system_preset;
        end;
        for preset_name, _ in pairs(self.database) do
            if not known_presets[preset_name] then
                known_presets[preset_name] = preset_name;
            end;
        end;
        local sorted_presets = {};
        for preset_name in pairs(known_presets) do
            table.insert(sorted_presets, preset_name);
        end;
        table.sort(sorted_presets);
        local final_preset_list = {};
        for _, system_preset in ipairs(self.system_presets) do
            table.insert(final_preset_list, system_preset);
        end;
        local has_custom_presets = false;
        for _, preset_name in ipairs(sorted_presets) do
            if not self:is_system_preset(preset_name) then
                has_custom_presets = true;
                break;
            end;
        end;
        if has_custom_presets then
            table.insert(final_preset_list, self.separator);
        end;
        for _, preset_name in ipairs(sorted_presets) do
            if not self:is_system_preset(preset_name) then
                table.insert(final_preset_list, preset_name);
            end;
        end;
        self.home.elements.preset_list:update(final_preset_list);
    end, 
    is_system_preset = function(self, preset_name)
        for _, system_preset in ipairs(self.system_presets) do
            if preset_name == system_preset then
                return true;
            end;
        end;
        return false;
    end, 
    is_separator = function(self, preset_name)
        return preset_name == self.separator;
    end, 
    save = function(self)
        local selected_index = self.home.elements.preset_list:get();
        local selected_name = self.home.elements.preset_list:list()[selected_index];
        if not selected_name or selected_name == "" then
            common.add_event("Invalid preset name", "triangle-exclamation");
            cvar.playvol:call("ui\\weapon_cant_buy", 1);
            return;
        elseif not self.database[selected_name] then
            common.add_event("Preset doesnt exist", "triangle-exclamation");
            cvar.playvol:call("ui\\weapon_cant_buy", 1);
            return;
        else
            local preset_setup = pui.setup({
                [1] = self.home.elements, 
                [2] = self.antiaim.elements, 
                [3] = self.antiaim.data, 
                [4] = self.other.elements
            }, true);
            local encoded_preset = base64.encode(msgpack.pack(preset_setup:save()));
            self.database[selected_name] = encoded_preset;
            db.snapshot555_555 = self.database;
            common.add_event("Preset saved successfully", "gear");
            cvar.playvol:call("ui\\beepclear", 1);
            self:update();
            return;
        end;
    end, 
    load = function(self)
        local selected_index = self.home.elements.preset_list:get();
        local selected_name = self.home.elements.preset_list:list()[selected_index];
        if not selected_name or not self.database[selected_name] then
            common.add_event("Failed to load", "triangle-exclamation");
            cvar.playvol:call("ui\\weapon_cant_buy", 1);
            return;
        else
            local preset_setup = pui.setup({
                [1] = self.home.elements, 
                [2] = self.antiaim.elements, 
                [3] = self.antiaim.data, 
                [4] = self.other.elements
            }, true);
            local decoded_preset = base64.decode(self.database[selected_name]);
            preset_setup:load((msgpack.unpack(decoded_preset)));
            common.add_event("Preset loaded successfully", "gear");
            cvar.playvol:call("ui\\beepclear", 1);
            return;
        end;
    end, 
    delete = function(self)
        local selected_index = self.home.elements.preset_list:get();
        local selected_name = self.home.elements.preset_list:list()[selected_index];
        if not selected_name or selected_name == "" then
            common.add_event("Invalid name", "triangle-exclamation");
            cvar.playvol:call("ui\\weapon_cant_buy", 1);
            return;
        elseif not self.database[selected_name] then
            common.add_event("Preset doesnt exist", "triangle-exclamation");
            cvar.playvol:call("ui\\weapon_cant_buy", 1);
            return;
        else
            self.database[selected_name] = nil;
            db.snapshot555_555 = self.database;
            common.add_event("Preset has been deleted", "gear");
            cvar.playvol:call("ui\\beepclear", 1);
            self:update();
            return;
        end;
    end, 
    export = function(self)
        local selected_index = self.home.elements.preset_list:get();
        local selected_name = self.home.elements.preset_list:list()[selected_index];
        if not selected_name or not self.database[selected_name] then
            common.add_event("Preset doesnt exist", "triangle-exclamation");
            cvar.playvol:call("ui\\weapon_cant_buy", 1);
            return;
        else
            clipboard.set(self.database[selected_name]);
            common.add_event("Preset has been exported to clipboard", "gear");
            cvar.playvol:call("ui\\beepclear", 1);
            return;
        end;
    end, 
    import = function(self)
        if clipboard.get() == nil then
            common.add_event("Clipboard is empty", "triangle-exclamation");
            cvar.playvol:call("ui\\weapon_cant_buy", 1);
            return;
        else
            local selected_index = self.home.elements.preset_list:get();
            local selected_name = self.home.elements.preset_list:list()[selected_index];
            self.database[selected_name] = clipboard.get();
            db.snapshot555_555 = self.database;
            common.add_event("Imported successfully", "gear");
            cvar.playvol:call("ui\\beepclear", 1);
            self:update();
            return;
        end;
    end, 
    create = function(self)
        local new_preset_name = self.home.elements.preset_input:get();
        local selected_index = self.home.elements.preset_list:get();
        local selected_name = self.home.elements.preset_list:list()[selected_index];
        if string.match(new_preset_name, "^%s*$") or new_preset_name == selected_name then
            common.add_event("Invalid name", "triangle-exclamation");
            cvar.playvol:call("ui\\weapon_cant_buy", 1);
            return;
        elseif #new_preset_name > 16 then
            common.add_event("Preset name cannot exceed 16 characters", "triangle-exclamation");
            cvar.playvol:call("ui\\weapon_cant_buy", 1);
            return;
        else
            local preset_setup = pui.setup({
                [1] = self.home.elements, 
                [2] = self.antiaim.elements, 
                [3] = self.antiaim.data, 
                [4] = self.other.elements
            }, true);
            local encoded_preset = base64.encode(msgpack.pack(preset_setup:save()));
            self.database[new_preset_name] = encoded_preset;
            db.snapshot555_555 = self.database;
            common.add_event("Preset has been created", "gear");
            cvar.playvol:call("ui\\beepclear", 1);
            self:update();
            return;
        end;
    end, 
    disabler = function(self)
        local selected_name = self.home.elements.preset_list:list()[self.home.elements.preset_list:get()];
        local system_preset_lookup = {};
        for _, system_preset in ipairs(self.system_presets) do
            system_preset_lookup[system_preset] = true;
        end;
        local is_system_preset = system_preset_lookup[selected_name];
        local is_separator = selected_name == self.separator;
        local disable_actions = is_system_preset or is_separator;
        local is_separator_selected = is_separator;
        local preset_buttons = self.home.elements.preset_buttons;
        preset_buttons.save:disabled(disable_actions);
        preset_buttons.delete:disabled(disable_actions);
        preset_buttons.import:disabled(disable_actions);
        preset_buttons.export:disabled(disable_actions);
        preset_buttons.load:disabled(is_separator_selected);
    end
}):struct("antiaim")({
    init = function(self)
        self.groups = {
            states = pui.create("\v\238\147\162", " ", 1), 
            builder = pui.create("\v\238\147\162", "builder", 2), 
            options = pui.create("\v\238\147\162", ""), 
            snap_builder = pui.create("\v\238\147\162", "snap builder")
        };
        self.e_teams = {
            [1] = "\v\226\128\162  \rCounter-Terrorists", 
            [2] = "\v\226\128\162  \rTerrorists"
        };
        self.e_states = {
            [1] = "\v\239\134\131     \rStanding", 
            [2] = "\v\239\156\140    \rRunning", 
            [3] = "\v\239\149\148     \rSlowing", 
            [4] = "\v\239\134\147   \rCrouching", 
            [5] = "\v\238\139\142    \rSneaking", 
            [6] = "\v\238\149\134    \rAir", 
            [7] = "\v\238\149\135  \rAir Crouching", 
            [8] = "\v\238\147\129   \rFreestanding", 
            [9] = "\v\239\129\185  \rManuals"
        };
        self.elements = {
            teams = self.groups.states:list("\v\239\131\128  \rSelect the state you want to configure.", self.e_teams), 
            states = self.groups.states:list("", self.e_states), 
            force_break_lc = self.groups.snap_builder:selectable("\a{Small Text}\226\128\162  \rForce Break LC", self.e_states), 
            hide_shots = self.groups.snap_builder:combo("    \a{Small Text}\226\164\183  \rHide Shots", "Favor Fire Rate", "Favor Fake Lag", "Break LC"), 
            options_gear = self.groups.options:label("\v\226\128\162  \rOptions  \v\239\134\178"), 
            options_table = {}
        };
        local options_panel = self.elements.options_gear:create();
        self.elements.options_table = {
            safe_head = options_panel:selectable("\v\226\128\162  \rSafe Head  \v\238\141\186", "\v\239\134\131     \rStanding", "\v\239\134\147   \rCrouching  \a{Small Text}+  \v\238\139\142  \rSneaking", "\v\238\149\135  \rAir Crouching  \a{Small Text}+  \rKnife/Taser"), 
            avoid_backstab = options_panel:switch("\v\226\128\162  \rAvoid Backstab  \v\239\155\181"), 
            fake_lag = options_panel:switch("\v\226\128\162  \rFluctuate Fake Lag  \v\239\131\133"), 
            fake_lag_type = options_panel:combo("    \v\226\164\183  \rType", "Always on", "R8 Revolver"), 
            tweaks = options_panel:selectable("\v\226\128\162  \rTweaks  \v\239\128\147", "Warmup", "No Enemies"), 
            tweaks_pitch = options_panel:combo("    \v\226\164\183  \rPitch", "Disabled", "Down", "Up"), 
            tweaks_yaw_type = options_panel:combo("    \v\226\164\183  \rYaw", "Spin", "Distortion", "L&R"), 
            tweaks_range = options_panel:slider("            \v\226\164\183  \rRange", 1, 180, 180, nil, "\194\176"), 
            tweaks_speed = options_panel:slider("            \v\226\164\183  \rSpeed", 1, 10, 2, nil, "t"), 
            tweaks_left_offset = options_panel:slider("            \v\226\164\183  \rLeft", -180, 180, -30, nil, "\194\176"), 
            tweaks_right_offset = options_panel:slider("            \v\226\164\183  \rRight", -180, 180, 30, nil, "\194\176")
        };
        self.elements.options_table.fake_lag_type:depend(self.elements.options_table.fake_lag);
        self.elements.options_table.safe_head:tooltip("Works only when the local player is hittable and positioned above the enemy.");
        self.elements.options_table.avoid_backstab:tooltip("Faces knife enemies when they are close to avoid one hit backstabs.");
        self.elements.options_table.fake_lag:tooltip("Don\226\128\153t use this if you throw nades with fake lag \226\128\148 it can break grenade helper lineups.");
        self.elements.options_table.tweaks:tooltip("Select a condition to view and configure anti aim settings that will only apply during that condition.");
        local builder_group = self.groups.builder;
        self.elements.disable_lc_grenade = self.groups.snap_builder:switch("    \a{Small Text}\226\164\183  \rDisable on Grenade");
        self.elements.disable_lc_grenade:tooltip("Disables defensive when holding a grenade, so you can throw it without issues.");
        self.elements.options_table.tweaks_pitch:depend({
            [1] = nil, 
            [2] = "Warmup", 
            [3] = "No Enemies", 
            [1] = self.elements.options_table.tweaks
        });
        self.elements.options_table.tweaks_yaw_type:depend({
            [1] = nil, 
            [2] = "Warmup", 
            [3] = "No Enemies", 
            [1] = self.elements.options_table.tweaks
        });
        self.elements.options_table.tweaks_range:depend({
            [1] = nil, 
            [2] = "Warmup", 
            [3] = "No Enemies", 
            [1] = self.elements.options_table.tweaks
        }, {
            [1] = nil, 
            [2] = "L&R", 
            [3] = true, 
            [1] = self.elements.options_table.tweaks_yaw_type
        });
        self.elements.options_table.tweaks_speed:depend({
            [1] = nil, 
            [2] = "Warmup", 
            [3] = "No Enemies", 
            [1] = self.elements.options_table.tweaks
        }, {
            [1] = nil, 
            [2] = "L&R", 
            [3] = true, 
            [1] = self.elements.options_table.tweaks_yaw_type
        });
        self.elements.options_table.tweaks_left_offset:depend({
            [1] = nil, 
            [2] = "Warmup", 
            [3] = "No Enemies", 
            [1] = self.elements.options_table.tweaks
        }, {
            [1] = nil, 
            [2] = "L&R", 
            [1] = self.elements.options_table.tweaks_yaw_type
        });
        self.elements.options_table.tweaks_right_offset:depend({
            [1] = nil, 
            [2] = "Warmup", 
            [3] = "No Enemies", 
            [1] = self.elements.options_table.tweaks
        }, {
            [1] = nil, 
            [2] = "L&R", 
            [1] = self.elements.options_table.tweaks_yaw_type
        });
        self.elements.freestanding_allowed = self.groups.builder:switch("\v\226\128\162  \rAllow  \v\238\147\129");
        self.data = {};
        for state_index, _ in ipairs(self.e_states) do
            self.data[state_index] = {};
            do
                local state_key = state_index;
                for team_index, _ in ipairs(self.e_teams) do
                    local states_control = self.elements.states;
                    local teams_control = self.elements.teams;
                    self.data[state_key][team_index] = {
                        yaw_mode = builder_group:slider("\v\226\128\162  \rMode  \v\239\151\189", 1, 2, 1, nil, function(mode_index)
                            return ({
                                [1] = "1-Way", 
                                [2] = "2-Way"
                            })[mode_index];
                        end):depend({
                            [1] = states_control, 
                            [2] = state_key
                        }, {
                            [1] = teams_control, 
                            [2] = team_index
                        }), 
                        yaw_offset = builder_group:slider("    \v\226\164\183  \rOffset", -180, 180, 0, nil, "\194\176"), 
                        modifier = builder_group:combo("\v\226\128\162  \rJitter  \v\239\151\189", "Disabled", "Offset", "Center", "Random", "Spin", "3-Way", "5-Way"):depend({
                            [1] = states_control, 
                            [2] = state_key
                        }, {
                            [1] = teams_control, 
                            [2] = team_index
                        }), 
                        modifier_offset = builder_group:slider("    \v\226\164\183  \rOffset", -180, 180, 0, nil, "\194\176"), 
                        body = builder_group:switch("\v\226\128\162  \rDesync  \v\239\151\189"):depend({
                            [1] = states_control, 
                            [2] = state_key
                        }, {
                            [1] = teams_control, 
                            [2] = team_index
                        })
                    };
                    local modifier_panel = self.data[state_key][team_index].modifier:create();
                    self.data[state_key][team_index].modifier_options = {
                        randomize = modifier_panel:switch("\v\226\128\162  \rRandomize  \a{Small Text}\239\148\162"), 
                        sliders = modifier_panel:slider("\v\226\128\162  \rSliders", 2, 8, 2)
                    };
                    do
                        local team_key = team_index;
                        for modifier_index = 1, 8 do
                            do
                                local modifier_key = modifier_index;
                                local modifier_slider = modifier_panel:slider(string.format("    \v\226\164\183  \r[%d] \aFFFFFF00(%d:%d)", modifier_key, state_key, team_key), -180, 180, 0, nil, "\194\176"):depend({
                                    [1] = states_control, 
                                    [2] = state_key
                                }, {
                                    [1] = teams_control, 
                                    [2] = team_key
                                }, {
                                    [1] = nil, 
                                    [2] = "Disabled", 
                                    [3] = true, 
                                    [1] = self.data[state_key][team_key].modifier
                                }, {
                                    [1] = self.data[state_key][team_key].modifier_options.sliders, 
                                    [2] = function()
                                        return modifier_key <= self.data[state_key][team_key].modifier_options.sliders:get();
                                    end
                                }, self.data[state_key][team_key].modifier_options.randomize);
                                self.data[state_key][team_key]["modifier_" .. modifier_key] = modifier_slider;
                            end;
                        end;
                        self.data[state_key][team_key].modifier_reset = modifier_panel:button("\aF44336FF\239\128\145 Reset", function()
                            for modifier_index = 1, 8 do
                                self.data[state_key][team_key]["modifier_" .. modifier_index]:reset();
                                self.data[state_key][team_key].modifier_options.sliders:reset();
                            end;
                        end, true):depend({
                            [1] = states_control, 
                            [2] = state_key
                        }, {
                            [1] = teams_control, 
                            [2] = team_key
                        }, {
                            [1] = nil, 
                            [2] = "Disabled", 
                            [3] = true, 
                            [1] = self.data[state_key][team_key].modifier
                        }, self.data[state_key][team_key].modifier_options.randomize);
                        self.data[state_key][team_key].modifier_randomize = modifier_panel:button("\v\239\148\162 \rRandomize", function()
                            for modifier_index = 1, 8 do
                                self.data[state_key][team_key]["modifier_" .. modifier_index]:set(math.random(-50, 50));
                                self.data[state_key][team_key].modifier_options.sliders:set(math.random(2, 8));
                            end;
                        end, true):depend({
                            [1] = states_control, 
                            [2] = state_key
                        }, {
                            [1] = teams_control, 
                            [2] = team_key
                        }, {
                            [1] = nil, 
                            [2] = "Disabled", 
                            [3] = true, 
                            [1] = self.data[state_key][team_key].modifier
                        }, self.data[state_key][team_key].modifier_options.randomize);
                        local body_panel = self.data[state_key][team_key].body:create();
                        self.data[state_key][team_key].body_options = {
                            separator = body_panel:label("\a{Small Text}\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128"), 
                            back_button = body_panel:button("\v\239\129\162  \a{Small Text}Back", function()
                                cvar.play:call("ui\\csgo_ui_contract_type1");
                                self.data[state_key][team_key].body_options.master:set(0);
                            end, true), 
                            inverter = body_panel:switch("\v\226\128\162  \rSide"), 
                            jitter = body_panel:switch("\v\226\128\162  \rJitter"), 
                            freestanding = body_panel:combo("\v\226\128\162  \rFreestanding", "Disabled", "Default", "Reversed"), 
                            type = body_panel:combo("\v\226\128\162  \rType", "Static", "Ticks", "Random"), 
                            type_ticks_value = body_panel:slider("    \v\226\164\183  \rValue", 3, 16, 4, nil, "t"), 
                            type_random_value = body_panel:slider("    \v\226\164\183  \rValue", 4, 16, 4), 
                            limit_type = body_panel:combo("\v\226\128\162  \rLimit Type", "Static", "Random", "Ticks"), 
                            left_limit = body_panel:slider("    \v\226\164\183  \rLeft", 0, 60, 58, nil, "\194\176"), 
                            right_limit = body_panel:slider("    \v\226\164\183  \rRight", 0, 60, 58, nil, "\194\176"), 
                            limit_min = body_panel:slider("    \v\226\164\183  \r[1]", 0, 60, 58, nil, "\194\176"), 
                            limit_max = body_panel:slider("    \v\226\164\183  \r[2]", 0, 60, 58, nil, "\194\176"), 
                            limit_timing = body_panel:slider("\v\226\128\162  \rTiming  \a{Small Text}\238\138\158", 1, 20, 2, nil, "t"), 
                            limit_tick_l = body_panel:slider("    \v\226\164\183  \r[1] ", 0, 60, 58, nil, "\194\176"), 
                            limit_tick_r = body_panel:slider("    \v\226\164\183  \r[2] ", 0, 60, 58, nil, "\194\176"), 
                            master = body_panel:slider("Master", 0, 2, 0), 
                            separator_2 = body_panel:label("\a{Small Text}\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128"), 
                            body_button = body_panel:button("\v\239\130\133  \a{Small Text}Other", function()
                                cvar.play:call("ui\\csgo_ui_contract_type1");
                                self.data[state_key][team_key].body_options.master:set(1);
                            end, true)
                        };
                        local yaw_mode_panel = self.data[state_key][team_key].yaw_mode:create();
                        self.data[state_key][team_key].yaw_options_ex = {
                            offset_left = yaw_mode_panel:slider("\v\226\128\162  \rLeft Offset", -180, 180, 0, nil, "\194\176"), 
                            offset_right = yaw_mode_panel:slider("\v\226\128\162  \rRight Offset", -180, 180, 0, nil, "\194\176"), 
                            master = yaw_mode_panel:slider("Master", 0, 2, 0), 
                            separator = yaw_mode_panel:label("\a{Small Text}\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128"), 
                            back_button = yaw_mode_panel:button("\v\239\129\162  \a{Small Text}Back", function()
                                cvar.play:call("ui\\csgo_ui_contract_type1");
                                self.data[state_key][team_key].yaw_options_ex.master:set(0);
                            end, true), 
                            separator_2 = yaw_mode_panel:label("\a{Small Text}\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128"), 
                            delay_button = yaw_mode_panel:button("\v\238\144\155  \a{Small Text}Delay", function()
                                cvar.play:call("ui\\csgo_ui_contract_type1");
                                self.data[state_key][team_key].yaw_options_ex.master:set(1);
                            end, true), 
                            delay = yaw_mode_panel:switch("\v\226\128\162  \rApply"), 
                            delay_sliders = yaw_mode_panel:slider("\v\226\128\162  \rSliders", 1, 8, 1)
                        };
                        for delay_index = 1, 8 do
                            local delay_label = string.format("    \v\226\164\183  \r[%d] \aFFFFFF00(%d:%d)", delay_index, state_key, team_key);
                            do
                                local delay_key = delay_index;
                                self.data[state_key][team_key]["delay_" .. delay_key] = yaw_mode_panel:slider(delay_label, 1, 20, 2, nil, "t"):depend({
                                    [1] = states_control, 
                                    [2] = state_key
                                }, {
                                    [1] = teams_control, 
                                    [2] = team_key
                                }, {
                                    [1] = nil, 
                                    [2] = 2, 
                                    [1] = self.data[state_key][team_key].yaw_mode
                                }, {
                                    [1] = nil, 
                                    [2] = 1, 
                                    [1] = self.data[state_key][team_key].yaw_options_ex.master
                                }, {
                                    [1] = self.data[state_key][team_key].yaw_options_ex.delay_sliders, 
                                    [2] = function()
                                        return delay_key <= self.data[state_key][team_key].yaw_options_ex.delay_sliders:get();
                                    end
                                }, self.data[state_key][team_key].yaw_options_ex.delay);
                            end;
                        end;
                        self.data[state_key][team_key].static_label = yaw_mode_panel:label("\a{Small Text}\226\128\162  Static"):depend({
                            [1] = states_control, 
                            [2] = state_key
                        }, {
                            [1] = teams_control, 
                            [2] = team_key
                        }, {
                            [1] = nil, 
                            [2] = 2, 
                            [1] = self.data[state_key][team_key].yaw_mode
                        }, {
                            [1] = nil, 
                            [2] = 1, 
                            [1] = self.data[state_key][team_key].yaw_options_ex.master
                        }, {
                            [1] = self.data[state_key][team_key].yaw_options_ex.delay_sliders, 
                            [2] = function()
                                return self.data[state_key][team_key].yaw_options_ex.delay_sliders:get() == 1;
                            end
                        }, self.data[state_key][team_key].yaw_options_ex.delay);
                        self.data[state_key][team_key].random_label = yaw_mode_panel:label("\a{Small Text}\226\128\162  Random"):depend({
                            [1] = states_control, 
                            [2] = state_key
                        }, {
                            [1] = teams_control, 
                            [2] = team_key
                        }, {
                            [1] = nil, 
                            [2] = 2, 
                            [1] = self.data[state_key][team_key].yaw_mode
                        }, {
                            [1] = nil, 
                            [2] = 1, 
                            [1] = self.data[state_key][team_key].yaw_options_ex.master
                        }, {
                            [1] = self.data[state_key][team_key].yaw_options_ex.delay_sliders, 
                            [2] = function()
                                return self.data[state_key][team_key].yaw_options_ex.delay_sliders:get() == 2;
                            end
                        }, self.data[state_key][team_key].yaw_options_ex.delay);
                        self.data[state_key][team_key].ways_label = yaw_mode_panel:label("\a{Small Text}\226\128\162  Ways"):depend({
                            [1] = states_control, 
                            [2] = state_key
                        }, {
                            [1] = teams_control, 
                            [2] = team_key
                        }, {
                            [1] = nil, 
                            [2] = 2, 
                            [1] = self.data[state_key][team_key].yaw_mode
                        }, {
                            [1] = nil, 
                            [2] = 1, 
                            [1] = self.data[state_key][team_key].yaw_options_ex.master
                        }, {
                            [1] = self.data[state_key][team_key].yaw_options_ex.delay_sliders, 
                            [2] = function()
                                return self.data[state_key][team_key].yaw_options_ex.delay_sliders:get() > 2;
                            end
                        }, self.data[state_key][team_key].yaw_options_ex.delay);
                        self.data[state_key][team_key].delay_reset = yaw_mode_panel:button("\aF44336FF\239\128\145 Reset", function()
                            for delay_index = 1, 8 do
                                self.data[state_key][team_key]["delay_" .. delay_index]:reset();
                                self.data[state_key][team_key].yaw_options_ex.delay_sliders:reset();
                            end;
                        end, true):depend({
                            [1] = states_control, 
                            [2] = state_key
                        }, {
                            [1] = teams_control, 
                            [2] = team_key
                        }, {
                            [1] = nil, 
                            [2] = 2, 
                            [1] = self.data[state_key][team_key].yaw_mode
                        }, {
                            [1] = nil, 
                            [2] = 1, 
                            [1] = self.data[state_key][team_key].yaw_options_ex.master
                        }, {
                            [1] = nil, 
                            [2] = 3, 
                            [3] = 8, 
                            [1] = self.data[state_key][team_key].yaw_options_ex.delay_sliders
                        }, self.data[state_key][team_key].yaw_options_ex.delay);
                        self.data[state_key][team_key].delay_randomize = yaw_mode_panel:button("\v\239\148\162 \rRandomize", function()
                            for delay_index = 1, 8 do
                                self.data[state_key][team_key]["delay_" .. delay_index]:set(math.random(1, 20));
                                self.data[state_key][team_key].yaw_options_ex.delay_sliders:set(math.random(3, 8));
                            end;
                        end, true):depend({
                            [1] = states_control, 
                            [2] = state_key
                        }, {
                            [1] = teams_control, 
                            [2] = team_key
                        }, {
                            [1] = nil, 
                            [2] = 2, 
                            [1] = self.data[state_key][team_key].yaw_mode
                        }, {
                            [1] = nil, 
                            [2] = 1, 
                            [1] = self.data[state_key][team_key].yaw_options_ex.master
                        }, {
                            [1] = nil, 
                            [2] = 3, 
                            [3] = 8, 
                            [1] = self.data[state_key][team_key].yaw_options_ex.delay_sliders
                        }, self.data[state_key][team_key].yaw_options_ex.delay);
                        self.data[state_key][team_key].forward_state = builder_group:button("\v\239\133\141  \rForward to the opposite side", function()
                            local opposite_team_index = team_key == 1 and 2 or 1;
                            local main_field_names = {
                                [1] = "yaw_mode", 
                                [2] = "yaw_offset", 
                                [3] = "modifier", 
                                [4] = "modifier_offset", 
                                [5] = "body"
                            };
                            local nested_field_names = {
                                yaw_options_ex = {
                                    [1] = "offset_left", 
                                    [2] = "offset_right", 
                                    [3] = "delay", 
                                    [4] = "delay_sliders", 
                                    [5] = "master"
                                }, 
                                modifier_options = {
                                    [1] = "randomize", 
                                    [2] = "sliders"
                                }, 
                                body_options = {
                                    [1] = "inverter", 
                                    [2] = "jitter", 
                                    [3] = "freestanding", 
                                    [4] = "type", 
                                    [5] = "type_ticks_value", 
                                    [6] = "type_random_value", 
                                    [7] = "limit_type", 
                                    [8] = "left_limit", 
                                    [9] = "right_limit", 
                                    [10] = "limit_min", 
                                    [11] = "limit_max", 
                                    [12] = "limit_timing", 
                                    [13] = "limit_tick_l", 
                                    [14] = "limit_tick_r", 
                                    [15] = "master"
                                }
                            };
                            local iterated_field_names = {};
                            for field_index = 1, 8 do
                                table.insert(iterated_field_names, "modifier_" .. field_index);
                                table.insert(iterated_field_names, "delay_" .. field_index);
                            end;
                            for _, field_name in ipairs(main_field_names) do
                                local source_field = self.data[state_key][team_key][field_name];
                                local target_field = self.data[state_key][opposite_team_index][field_name];
                                if source_field and target_field then
                                    target_field:set(source_field:get());
                                end;
                            end;
                            for group_name, field_names in pairs(nested_field_names) do
                                for _, field_name in ipairs(field_names) do
                                    local source_group = self.data[state_key][team_key][group_name];
                                    local target_group = self.data[state_key][opposite_team_index][group_name];
                                    if source_group and target_group and source_group[field_name] and target_group[field_name] then
                                        target_group[field_name]:set(source_group[field_name]:get());
                                    end;
                                end;
                            end;
                            for _, field_name in ipairs(iterated_field_names) do
                                local source_field = self.data[state_key][team_key][field_name];
                                local target_field = self.data[state_key][opposite_team_index][field_name];
                                if source_field and target_field then
                                    target_field:set(source_field:get());
                                end;
                            end;
                            local tickbase_field_names = {
                                [1] = "tickbase", 
                                [2] = "tickbase_randomize", 
                                [3] = "tickbase_choke", 
                                [4] = "tickbase_rndm_type", 
                                [5] = "tickbase_rndm", 
                                [6] = "tickbase_rndm_2", 
                                [7] = "tickbase_sliders"
                            };
                            for _, field_name in ipairs(tickbase_field_names) do
                                local source_field = self.data[state_key][team_key][field_name];
                                local target_field = self.data[state_key][opposite_team_index][field_name];
                                if source_field and target_field then
                                    target_field:set(source_field:get());
                                end;
                            end;
                            for tickbase_index = 1, 8 do
                                local source_tickbase = self.data[state_key][team_key]["tickbase_" .. tickbase_index];
                                local target_tickbase = self.data[state_key][opposite_team_index]["tickbase_" .. tickbase_index];
                                if source_tickbase and target_tickbase then
                                    target_tickbase:set(source_tickbase:get());
                                end;
                            end;
                            common.add_event("Settings forwarded to the opposite side successfully", "gear");
                            cvar.playvol:call("ui\\beepclear", 1);
                        end, true):depend({
                            [1] = states_control, 
                            [2] = state_key
                        }, {
                            [1] = teams_control, 
                            [2] = team_key
                        }):tooltip("Forwards the builder settings, including tickbase options to the same state on the opposite team.");
                        self.data[state_key][team_key].copy = builder_group:button("\v\239\131\133", function()
                            local builder_setup = pui.setup({
                                [1] = self.data[state_key][team_key]
                            }, true);
                            local encoded_builder = base64.encode(msgpack.pack(builder_setup:save()));
                            clipboard.set(encoded_builder);
                            common.add_event("Settings copied to clipboard successfully", "gear");
                            cvar.playvol:call("ui\\beepclear", 1);
                        end, true):depend({
                            [1] = states_control, 
                            [2] = state_key
                        }, {
                            [1] = teams_control, 
                            [2] = team_key
                        }):tooltip("Copy\n\n\a{Small Text}Copies builder settings, including tickbase options, to the clipboard.");
                        self.data[state_key][team_key].paste = builder_group:button("\v\239\131\170", function()
                            local builder_setup = pui.setup({
                                [1] = self.data[state_key][team_key]
                            }, true);
                            local decoded_builder = base64.decode(clipboard.get());
                            builder_setup:load((msgpack.unpack(decoded_builder)));
                            common.add_event("Settings pasted from clipboard successfully", "gear");
                            cvar.playvol:call("ui\\beepclear", 1);
                        end, true):depend({
                            [1] = states_control, 
                            [2] = state_key
                        }, {
                            [1] = teams_control, 
                            [2] = team_key
                        }):tooltip("Paste\n\n\a{Small Text}Pastes builder and tickbase settings from the clipboard.");
                        self.data[state_key][team_key].tickbase = self.groups.snap_builder:combo("\a{Small Text}\226\128\162  \rTickbase", "Neverlose", "Nyanza"):depend({
                            [1] = states_control, 
                            [2] = state_key
                        }, {
                            [1] = teams_control, 
                            [2] = team_key
                        });
                        self.data[state_key][team_key].tickbase_randomize = self.data[state_key][team_key].tickbase:create():switch("\a{Small Text}\226\128\162  \rRandomize  \a{Small Text}\239\148\162", true):depend({
                            [1] = states_control, 
                            [2] = state_key
                        }, {
                            [1] = teams_control, 
                            [2] = team_key
                        }, {
                            [1] = nil, 
                            [2] = "Nyanza", 
                            [1] = self.data[state_key][team_key].tickbase
                        });
                        self.data[state_key][team_key].tickbase_choke = self.data[state_key][team_key].tickbase:create():slider("    \a{Small Text}\226\164\183  \rChoke", 2, 22, 16, nil, function(choke_value)
                            return ({
                                [1] = nil, 
                                [2] = "Sharp", 
                                [16] = "Default", 
                                [22] = "Smooth"
                            })[choke_value] or choke_value .. "t";
                        end):depend({
                            [1] = states_control, 
                            [2] = state_key
                        }, {
                            [1] = teams_control, 
                            [2] = team_key
                        }, {
                            [1] = nil, 
                            [2] = "Nyanza", 
                            [1] = self.data[state_key][team_key].tickbase
                        }, {
                            [1] = nil, 
                            [2] = false, 
                            [1] = self.data[state_key][team_key].tickbase_randomize
                        });
                        self.data[state_key][team_key].tickbase_rndm_type = self.data[state_key][team_key].tickbase:create():combo("\a{Small Text}\226\128\162  \rType", "Default", "Ways"):depend({
                            [1] = states_control, 
                            [2] = state_key
                        }, {
                            [1] = teams_control, 
                            [2] = team_key
                        }, {
                            [1] = nil, 
                            [2] = "Nyanza", 
                            [1] = self.data[state_key][team_key].tickbase
                        }, {
                            [1] = nil, 
                            [2] = true, 
                            [1] = self.data[state_key][team_key].tickbase_randomize
                        });
                        self.data[state_key][team_key].tickbase_rndm = self.data[state_key][team_key].tickbase:create():slider("    \a{Small Text}\226\164\183  \r[1]", 2, 22, 15, nil, function(tickbase_value)
                            return ({
                                [1] = nil, 
                                [2] = "Sharp", 
                                [22] = "Smooth", 
                                [15] = "Default"
                            })[tickbase_value] or tickbase_value .. "t";
                        end):depend({
                            [1] = states_control, 
                            [2] = state_key
                        }, {
                            [1] = teams_control, 
                            [2] = team_key
                        }, {
                            [1] = nil, 
                            [2] = "Nyanza", 
                            [1] = self.data[state_key][team_key].tickbase
                        }, {
                            [1] = nil, 
                            [2] = true, 
                            [1] = self.data[state_key][team_key].tickbase_randomize
                        }, {
                            [1] = nil, 
                            [2] = "Default", 
                            [1] = self.data[state_key][team_key].tickbase_rndm_type
                        });
                        self.data[state_key][team_key].tickbase_rndm_2 = self.data[state_key][team_key].tickbase:create():slider("    \a{Small Text}\226\164\183  \r[2]", 2, 22, 16, nil, function(tickbase_value)
                            return ({
                                [1] = nil, 
                                [2] = "Sharp", 
                                [16] = "Default", 
                                [22] = "Smooth"
                            })[tickbase_value] or tickbase_value .. "t";
                        end):depend({
                            [1] = states_control, 
                            [2] = state_key
                        }, {
                            [1] = teams_control, 
                            [2] = team_key
                        }, {
                            [1] = nil, 
                            [2] = "Nyanza", 
                            [1] = self.data[state_key][team_key].tickbase
                        }, {
                            [1] = nil, 
                            [2] = true, 
                            [1] = self.data[state_key][team_key].tickbase_randomize
                        }, {
                            [1] = nil, 
                            [2] = "Default", 
                            [1] = self.data[state_key][team_key].tickbase_rndm_type
                        });
                        self.data[state_key][team_key].tickbase_sliders = self.data[state_key][team_key].tickbase:create():slider("\a{Small Text}\226\128\162  \rSliders", 2, 8, 3):depend({
                            [1] = states_control, 
                            [2] = state_key
                        }, {
                            [1] = teams_control, 
                            [2] = team_key
                        }, {
                            [1] = nil, 
                            [2] = "Nyanza", 
                            [1] = self.data[state_key][team_key].tickbase
                        }, {
                            [1] = nil, 
                            [2] = true, 
                            [1] = self.data[state_key][team_key].tickbase_randomize
                        }, {
                            [1] = nil, 
                            [2] = "Ways", 
                            [1] = self.data[state_key][team_key].tickbase_rndm_type
                        });
                        for tickbase_index = 1, 8 do
                            local tickbase_label = string.format("    \a{Small Text}\226\164\183  \r[%d] \aFFFFFF00(%d:%d)", tickbase_index, state_key, team_key);
                            do
                                local tickbase_key = tickbase_index;
                                local tickbase_slider = self.data[state_key][team_key].tickbase:create():slider(tickbase_label, 2, 22, math.random(15, 16), nil, "t"):depend({
                                    [1] = states_control, 
                                    [2] = state_key
                                }, {
                                    [1] = teams_control, 
                                    [2] = team_key
                                }, {
                                    [1] = nil, 
                                    [2] = "Nyanza", 
                                    [1] = self.data[state_key][team_key].tickbase
                                }, {
                                    [1] = nil, 
                                    [2] = true, 
                                    [1] = self.data[state_key][team_key].tickbase_randomize
                                }, {
                                    [1] = nil, 
                                    [2] = "Ways", 
                                    [1] = self.data[state_key][team_key].tickbase_rndm_type
                                }, {
                                    [1] = self.data[state_key][team_key].tickbase_sliders, 
                                    [2] = function()
                                        return tickbase_key <= self.data[state_key][team_key].tickbase_sliders:get();
                                    end
                                });
                                self.data[state_key][team_key]["tickbase_" .. tickbase_key] = tickbase_slider;
                            end;
                        end;
                        self.data[state_key][team_key].tickbase_reset = self.data[state_key][team_key].tickbase:create():button("\aF44336FF\239\128\145 Reset", function()
                            for tickbase_index = 1, 8 do
                                self.data[state_key][team_key]["tickbase_" .. tickbase_index]:set(math.random(2, 22));
                                self.data[state_key][team_key].tickbase_sliders:set(3);
                            end;
                        end, true):depend({
                            [1] = states_control, 
                            [2] = state_key
                        }, {
                            [1] = teams_control, 
                            [2] = team_key
                        }, {
                            [1] = nil, 
                            [2] = "Nyanza", 
                            [1] = self.data[state_key][team_key].tickbase
                        }, {
                            [1] = nil, 
                            [2] = true, 
                            [1] = self.data[state_key][team_key].tickbase_randomize
                        }, {
                            [1] = nil, 
                            [2] = "Ways", 
                            [1] = self.data[state_key][team_key].tickbase_rndm_type
                        });
                        self.data[state_key][team_key].tickbase_randomize_x = self.data[state_key][team_key].tickbase:create():button("\a{Small Text}\239\148\162  \rRandomize", function()
                            for tickbase_index = 1, 8 do
                                self.data[state_key][team_key]["tickbase_" .. tickbase_index]:set(math.random(1, 20));
                                self.data[state_key][team_key].tickbase_sliders:set(math.random(3, 6));
                            end;
                        end, true):depend({
                            [1] = states_control, 
                            [2] = state_key
                        }, {
                            [1] = teams_control, 
                            [2] = team_key
                        }, {
                            [1] = nil, 
                            [2] = "Nyanza", 
                            [1] = self.data[state_key][team_key].tickbase
                        }, {
                            [1] = nil, 
                            [2] = true, 
                            [1] = self.data[state_key][team_key].tickbase_randomize
                        }, {
                            [1] = nil, 
                            [2] = "Ways", 
                            [1] = self.data[state_key][team_key].tickbase_rndm_type
                        });
                        self.data[state_key][team_key].yaw_mode:depend({
                            [1] = self.elements.states, 
                            [2] = function(state_control)
                                return state_control.value ~= 9;
                            end
                        });
                        self.data[state_key][team_key].modifier_options.sliders:depend({
                            [1] = states_control, 
                            [2] = state_key
                        }, {
                            [1] = teams_control, 
                            [2] = team_key
                        }, {
                            [1] = nil, 
                            [2] = "Disabled", 
                            [3] = true, 
                            [1] = self.data[state_key][team_key].modifier
                        }, self.data[state_key][team_key].modifier_options.randomize);
                        self.data[state_key][team_key].modifier_options.randomize:depend({
                            [1] = states_control, 
                            [2] = state_key
                        }, {
                            [1] = teams_control, 
                            [2] = team_key
                        }, {
                            [1] = nil, 
                            [2] = "Disabled", 
                            [3] = true, 
                            [1] = self.data[state_key][team_key].modifier
                        });
                        self.data[state_key][team_key].modifier_offset:depend({
                            [1] = states_control, 
                            [2] = state_key
                        }, {
                            [1] = teams_control, 
                            [2] = team_key
                        }, {
                            [1] = nil, 
                            [2] = "Disabled", 
                            [3] = true, 
                            [1] = self.data[state_key][team_key].modifier
                        }, {
                            [1] = nil, 
                            [2] = false, 
                            [1] = self.data[state_key][team_key].modifier_options.randomize
                        });
                        self.data[state_key][team_key].yaw_options_ex.offset_left:depend({
                            [1] = states_control, 
                            [2] = state_key
                        }, {
                            [1] = teams_control, 
                            [2] = team_key
                        }, {
                            [1] = nil, 
                            [2] = 2, 
                            [1] = self.data[state_key][team_key].yaw_mode
                        }, {
                            [1] = nil, 
                            [2] = 0, 
                            [1] = self.data[state_key][team_key].yaw_options_ex.master
                        });
                        self.data[state_key][team_key].yaw_options_ex.offset_right:depend({
                            [1] = states_control, 
                            [2] = state_key
                        }, {
                            [1] = teams_control, 
                            [2] = team_key
                        }, {
                            [1] = nil, 
                            [2] = 2, 
                            [1] = self.data[state_key][team_key].yaw_mode
                        }, {
                            [1] = nil, 
                            [2] = 0, 
                            [1] = self.data[state_key][team_key].yaw_options_ex.master
                        });
                        self.data[state_key][team_key].yaw_options_ex.separator:depend({
                            [1] = states_control, 
                            [2] = state_key
                        }, {
                            [1] = teams_control, 
                            [2] = team_key
                        }, {
                            [1] = nil, 
                            [2] = 2, 
                            [1] = self.data[state_key][team_key].yaw_mode
                        }, {
                            [1] = nil, 
                            [2] = 1, 
                            [3] = 2, 
                            [1] = self.data[state_key][team_key].yaw_options_ex.master
                        });
                        self.data[state_key][team_key].yaw_options_ex.back_button:depend({
                            [1] = states_control, 
                            [2] = state_key
                        }, {
                            [1] = teams_control, 
                            [2] = team_key
                        }, {
                            [1] = nil, 
                            [2] = 2, 
                            [1] = self.data[state_key][team_key].yaw_mode
                        }, {
                            [1] = nil, 
                            [2] = 1, 
                            [3] = 2, 
                            [1] = self.data[state_key][team_key].yaw_options_ex.master
                        });
                        self.data[state_key][team_key].yaw_options_ex.separator_2:depend({
                            [1] = states_control, 
                            [2] = state_key
                        }, {
                            [1] = teams_control, 
                            [2] = team_key
                        }, {
                            [1] = nil, 
                            [2] = 2, 
                            [1] = self.data[state_key][team_key].yaw_mode
                        }, {
                            [1] = nil, 
                            [2] = 0, 
                            [1] = self.data[state_key][team_key].yaw_options_ex.master
                        });
                        self.data[state_key][team_key].yaw_options_ex.delay_button:depend({
                            [1] = states_control, 
                            [2] = state_key
                        }, {
                            [1] = teams_control, 
                            [2] = team_key
                        }, {
                            [1] = nil, 
                            [2] = 2, 
                            [1] = self.data[state_key][team_key].yaw_mode
                        }, {
                            [1] = nil, 
                            [2] = 0, 
                            [1] = self.data[state_key][team_key].yaw_options_ex.master
                        });
                        self.data[state_key][team_key].yaw_options_ex.delay:depend({
                            [1] = states_control, 
                            [2] = state_key
                        }, {
                            [1] = teams_control, 
                            [2] = team_key
                        }, {
                            [1] = nil, 
                            [2] = 2, 
                            [1] = self.data[state_key][team_key].yaw_mode
                        }, {
                            [1] = nil, 
                            [2] = 1, 
                            [1] = self.data[state_key][team_key].yaw_options_ex.master
                        });
                        self.data[state_key][team_key].yaw_options_ex.delay_sliders:depend({
                            [1] = states_control, 
                            [2] = state_key
                        }, {
                            [1] = teams_control, 
                            [2] = team_key
                        }, {
                            [1] = nil, 
                            [2] = 2, 
                            [1] = self.data[state_key][team_key].yaw_mode
                        }, {
                            [1] = nil, 
                            [2] = 1, 
                            [1] = self.data[state_key][team_key].yaw_options_ex.master
                        }, self.data[state_key][team_key].yaw_options_ex.delay);
                        self.data[state_key][team_key].body_options.type:depend({
                            [1] = nil, 
                            [2] = 0, 
                            [1] = self.data[state_key][team_key].body_options.master
                        }, self.data[state_key][team_key].body);
                        self.data[state_key][team_key].body_options.type_ticks_value:depend({
                            [1] = nil, 
                            [2] = 0, 
                            [1] = self.data[state_key][team_key].body_options.master
                        }, {
                            [1] = nil, 
                            [2] = "Ticks", 
                            [1] = self.data[state_key][team_key].body_options.type
                        }, self.data[state_key][team_key].body);
                        self.data[state_key][team_key].body_options.type_random_value:depend({
                            [1] = nil, 
                            [2] = 0, 
                            [1] = self.data[state_key][team_key].body_options.master
                        }, {
                            [1] = nil, 
                            [2] = "Random", 
                            [1] = self.data[state_key][team_key].body_options.type
                        }, self.data[state_key][team_key].body);
                        self.data[state_key][team_key].body_options.freestanding:depend({
                            [1] = nil, 
                            [2] = 1, 
                            [3] = 2, 
                            [1] = self.data[state_key][team_key].body_options.master
                        }, self.data[state_key][team_key].body);
                        self.data[state_key][team_key].body_options.limit_type:depend({
                            [1] = nil, 
                            [2] = 1, 
                            [3] = 2, 
                            [1] = self.data[state_key][team_key].body_options.master
                        }, self.data[state_key][team_key].body);
                        self.data[state_key][team_key].body_options.left_limit:depend({
                            [1] = nil, 
                            [2] = 1, 
                            [3] = 2, 
                            [1] = self.data[state_key][team_key].body_options.master
                        }, {
                            [1] = nil, 
                            [2] = "Static", 
                            [1] = self.data[state_key][team_key].body_options.limit_type
                        }, self.data[state_key][team_key].body);
                        self.data[state_key][team_key].body_options.right_limit:depend({
                            [1] = nil, 
                            [2] = 1, 
                            [3] = 2, 
                            [1] = self.data[state_key][team_key].body_options.master
                        }, {
                            [1] = nil, 
                            [2] = "Static", 
                            [1] = self.data[state_key][team_key].body_options.limit_type
                        }, self.data[state_key][team_key].body);
                        self.data[state_key][team_key].body_options.limit_min:depend({
                            [1] = nil, 
                            [2] = 1, 
                            [3] = 2, 
                            [1] = self.data[state_key][team_key].body_options.master
                        }, {
                            [1] = nil, 
                            [2] = "Random", 
                            [1] = self.data[state_key][team_key].body_options.limit_type
                        }, self.data[state_key][team_key].body);
                        self.data[state_key][team_key].body_options.limit_max:depend({
                            [1] = nil, 
                            [2] = 1, 
                            [3] = 2, 
                            [1] = self.data[state_key][team_key].body_options.master
                        }, {
                            [1] = nil, 
                            [2] = "Random", 
                            [1] = self.data[state_key][team_key].body_options.limit_type
                        }, self.data[state_key][team_key].body);
                        self.data[state_key][team_key].body_options.limit_timing:depend({
                            [1] = nil, 
                            [2] = 1, 
                            [3] = 2, 
                            [1] = self.data[state_key][team_key].body_options.master
                        }, {
                            [1] = nil, 
                            [2] = "Ticks", 
                            [1] = self.data[state_key][team_key].body_options.limit_type
                        }, self.data[state_key][team_key].body);
                        self.data[state_key][team_key].body_options.limit_tick_l:depend({
                            [1] = nil, 
                            [2] = 1, 
                            [3] = 2, 
                            [1] = self.data[state_key][team_key].body_options.master
                        }, {
                            [1] = nil, 
                            [2] = "Ticks", 
                            [1] = self.data[state_key][team_key].body_options.limit_type
                        }, self.data[state_key][team_key].body);
                        self.data[state_key][team_key].body_options.limit_tick_r:depend({
                            [1] = nil, 
                            [2] = 1, 
                            [3] = 2, 
                            [1] = self.data[state_key][team_key].body_options.master
                        }, {
                            [1] = nil, 
                            [2] = "Ticks", 
                            [1] = self.data[state_key][team_key].body_options.limit_type
                        }, self.data[state_key][team_key].body);
                        self.data[state_key][team_key].body_options.jitter:depend({
                            [1] = nil, 
                            [2] = 0, 
                            [1] = self.data[state_key][team_key].body_options.master
                        }, self.data[state_key][team_key].body);
                        self.data[state_key][team_key].body_options.inverter:depend({
                            [1] = nil, 
                            [2] = 1, 
                            [3] = 2, 
                            [1] = self.data[state_key][team_key].body_options.master
                        }, self.data[state_key][team_key].body);
                        self.data[state_key][team_key].body_options.separator:depend({
                            [1] = nil, 
                            [2] = 1, 
                            [3] = 2, 
                            [1] = self.data[state_key][team_key].body_options.master
                        }, self.data[state_key][team_key].body);
                        self.data[state_key][team_key].body_options.back_button:depend({
                            [1] = nil, 
                            [2] = 1, 
                            [3] = 2, 
                            [1] = self.data[state_key][team_key].body_options.master
                        }, self.data[state_key][team_key].body);
                        self.data[state_key][team_key].body_options.separator_2:depend({
                            [1] = nil, 
                            [2] = 0, 
                            [1] = self.data[state_key][team_key].body_options.master
                        }, self.data[state_key][team_key].body);
                        self.data[state_key][team_key].body_options.body_button:depend({
                            [1] = nil, 
                            [2] = 0, 
                            [1] = self.data[state_key][team_key].body_options.master
                        }, self.data[state_key][team_key].body);
                        self.data[state_key][team_key].body_options.master:depend({
                            [1] = nil, 
                            [2] = 100, 
                            [1] = self.home.elements.progress_version_bar
                        });
                        self.data[state_key][team_key].yaw_offset:depend({
                            [1] = states_control, 
                            [2] = state_key
                        }, {
                            [1] = teams_control, 
                            [2] = team_key
                        }, {
                            [1] = nil, 
                            [2] = 1, 
                            [1] = self.data[state_key][team_key].yaw_mode
                        }, {
                            [1] = self.elements.states, 
                            [2] = function(state_control)
                                return state_control.value ~= 9;
                            end
                        });
                        self.data[state_key][team_key].yaw_options_ex.master:depend({
                            [1] = nil, 
                            [2] = 100, 
                            [1] = self.home.elements.progress_version_bar
                        });
                        self.elements.freestanding_allowed:depend({
                            [1] = nil, 
                            [2] = 8, 
                            [1] = states_control
                        });
                    end;
                end;
            end;
        end;
        self.elements.builder_separator = self.groups.builder:label("\a{Small Text}\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128\226\148\128");
        self.elements.hotkeys = self.groups.builder:label("\v\226\128\162  \rHotkeys  \a{Small Text}\239\159\153");
        self.elements.manual_yaw = self.elements.hotkeys:create():combo("\v\226\128\162  \rManuals  \v\239\129\185", "Disabled", "Left", "Right", "Forward");
        self.elements.freestanding = self.elements.hotkeys:create():switch("\v\226\128\162  \rFreestanding  \v\238\147\129");
        self.elements.body_fs = self.elements.hotkeys:create():switch("    \v\226\164\183  \rBody Freestanding");
        self.elements.disablers = self.elements.hotkeys:create():selectable("    \v\226\164\183  \rDisablers  \v\239\131\128", {
            [1] = "\v\239\134\131     \rStanding", 
            [2] = "\v\239\156\140    \rRunning", 
            [3] = "\v\239\149\148     \rSlowing", 
            [4] = "\v\239\134\147   \rCrouching", 
            [5] = "\v\238\139\142    \rSneaking", 
            [6] = "\v\238\149\134    \rAir", 
            [7] = "\v\238\149\135  \rAir Crouching"
        });
        self.elements.disablers:tooltip("Disables freestanding on the selected states.");
    end
}):struct("other")({
    init = function(self)
        self.groups = {
            animations_movement = pui.create("\v\239\139\155", "Player Animations"), 
            visuals = pui.create("\v\239\139\155", "Visuals", 2), 
            aimbot = pui.create("\v\239\139\155", "Aimbot"), 
            other_visuals = pui.create("\v\239\139\155", ""), 
            other = pui.create("\v\239\139\155", "Other"), 
            movement = pui.create("\v\239\139\155", "Movement")
        };
        self.elements = {
            interpolating = self.groups.animations_movement:slider("\v\238\146\157  \rInterpolating", 0, 14, 9, nil, function(interpolation_value)
                if interpolation_value == 0 then
                    return "Default";
                elseif interpolation_value == 9 then
                    return "Medium";
                elseif interpolation_value == 14 then
                    return "High";
                else
                    return interpolation_value .. "t";
                end;
            end), 
            leaning = self.groups.animations_movement:slider("\v\239\134\131   \rLeaning", 0, 100, 0, 0.01, function(leaning_value)
                if leaning_value == 0 then
                    return "Default";
                elseif leaning_value == 35 then
                    return "Small";
                elseif leaning_value == 50 then
                    return "Medium";
                elseif leaning_value == 75 then
                    return "High";
                elseif leaning_value == 100 then
                    return "Extreme";
                else
                    return leaning_value .. "%";
                end;
            end), 
            falling = self.groups.animations_movement:slider("\v\238\149\134  \rFalling", 0, 10, 0, 0.1, function(falling_value)
                if falling_value == 0 then
                    return "Default";
                elseif falling_value == 5 then
                    return "Force";
                elseif falling_value == 10 then
                    return "Maximum";
                else
                    return falling_value .. "x";
                end;
            end), 
            walking = self.groups.animations_movement:slider("\v\239\149\148   \rWalking", 0, 2, 0, nil, function(walking_value)
                if walking_value == 0 then
                    return "Default";
                elseif walking_value == 1 then
                    return "Force";
                elseif walking_value == 2 then
                    return "Jitter";
                else
                    return nil;
                end;
            end), 
            no_fall_damage = self.groups.movement:switch("\v\238\149\135   \rNo Fall Damage"), 
            fast_ladder = self.groups.movement:switch("\v\239\151\133    \rFast Ladder"), 
            unlock_fakelatency = self.groups.aimbot:switch("\v\239\163\157   \rUnlock Fake Latency"), 
            force_teamaimbot = self.groups.aimbot:switch("\v\239\129\173    \rForce Teammate Aimbot"), 
            freezetime_fakeduck = self.groups.aimbot:switch("\v\239\155\152    \rFreezetime Fakeduck"), 
            custom_fakeduck = self.groups.aimbot:switch("\v\238\146\150  \rCustom Fakeduck Speed", false, function(fakeduck_panel)
                return {
                    scale = fakeduck_panel:slider("\v\226\164\183  \rScale", 15, 150, 150, nil, function(fakeduck_scale)
                        if fakeduck_scale == 15 then
                            return "Slow";
                        elseif fakeduck_scale == 80 then
                            return "Default";
                        elseif fakeduck_scale == 150 then
                            return "Fast";
                        else
                            return nil;
                        end;
                    end)
                };
            end), 
            aspectratio = self.groups.visuals:label("\v\238\134\181  \rAspect Ratio", function(aspectratio_panel)
                return {
                    scale = aspectratio_panel:slider("\v\226\164\183  \rValue", 50, 300, 177, 0.01, function(aspectratio_value)
                        if aspectratio_value == 177 then
                            return "16:9";
                        elseif aspectratio_value == 161 then
                            return "16:10";
                        elseif aspectratio_value == 150 then
                            return "3:2";
                        elseif aspectratio_value == 133 then
                            return "4:3";
                        elseif aspectratio_value == 125 then
                            return "5:4";
                        else
                            return nil;
                        end;
                    end)
                };
            end), 
            viewmodel = self.groups.visuals:label("\v\238\149\142  \rViewmodel", function(viewmodel_panel)
                return {
                    fov = viewmodel_panel:slider("\v\226\128\162  \rField of View", -100, 100, 68, 1), 
                    axis_x = viewmodel_panel:slider("    \v\226\164\183  \rX Axis", -150, 150, 0, 0.1), 
                    axis_y = viewmodel_panel:slider("    \v\226\164\183  \rY Axis", -150, 150, 0, 0.1), 
                    axis_z = viewmodel_panel:slider("    \v\226\164\183  \rZ Axis", -150, 150, 0, 0.1), 
                    main_hand = viewmodel_panel:combo("\v\226\128\162  \rMain Hand", "Left", "Right"), 
                    left_hand = viewmodel_panel:switch("    \v\226\164\183  \rKnife Left Hand"), 
                    right_hand = viewmodel_panel:switch("    \v\226\164\183  \rKnife Right Hand"), 
                    csco_roll = viewmodel_panel:switch("\v\226\128\162  \rCS:CO Roll")
                };
            end), 
            manual_arrows = self.groups.visuals:switch("\v\239\129\185 \rManual Arrows"), 
            keep_model_transparency = self.groups.visuals:switch("\v\238\145\191   \rKeep Model Transparency", false, function(transparency_panel)
                return {
                    scale = transparency_panel:slider("\v\226\164\183  \rFade Duration", 1, 20, 10, nil, function(fade_duration)
                        return fade_duration == 1 and "Smooth" or fade_duration == 10 and "GS" or fade_duration == 20 and "Default";
                    end)
                };
            end, ""), 
            log_events = self.groups.other:label("\v\238\145\178   \rLog Events", function(log_events_panel)
                return {
                    damage_dealt = log_events_panel:switch("\v\226\128\162  \rDamage Dealt"), 
                    purchases = log_events_panel:switch("\v\226\128\162  \rPurchases"), 
                    prefix = log_events_panel:input("    \v\226\164\183  \rPrefix", "Nyanza"), 
                    button = log_events_panel:button("   \v\238\136\134  \rPrint the Instruction to the Chat    ", function(_)
                        print_chat("\004 \002Prefix Commands\001: ");
                        print_chat("\004 \015p=\001 \226\128\148 Set custom prefix");
                        print_chat("\004 \015nh\001 \226\128\148 Disable color");
                        print_chat("\004 \015b=( )\001 \226\128\148 Use round brackets");
                        print_chat("\004 \015nb\001 \226\128\148 Remove brackets");
                        print_chat("\004 \015np\001 \226\128\148 Disable prefix");
                        print_chat("\004 \016Example\001 (\bCopy!\001): p=lagsight b=||");
                    end, true), 
                    main_accent = log_events_panel:color_picker("\v\226\128\162  \rMain Accent", color(255, 255, 255, 255)), 
                    prefix_accent = log_events_panel:color_picker("    \v\226\164\183  \rPrefix", color(255, 255, 255, 255))
                };
            end), 
            clientside_nickname = self.groups.other:switch("\v\239\138\187   \rClient Side Nickname", false, function(nickname_panel)
                return {
                    input = nickname_panel:input("\v\226\128\162  \rEnter Nickname", "lagsight")
                };
            end, ""), 
            custom_scope = self.groups.visuals:switch("\v\239\129\155   \rCustom Scope Overlay", false, function(scope_panel)
                return {
                    rotated = scope_panel:switch(" \v\226\128\162  \rRotated"), 
                    size = scope_panel:slider("    \v\226\164\183  \rSize", 10, 300, 200), 
                    gap = scope_panel:slider("    \v\226\164\183  \rGap", 1, 300, 10), 
                    main_accent = scope_panel:color_picker("\v\226\128\162  \rMain Accent", color(255, 255, 255, 160)), 
                    edge_accent = scope_panel:color_picker("    \v\226\164\183  \rEdge", color(0, 0, 0, 0))
                };
            end), 
            damage_indicator = self.groups.visuals:switch("\v\239\155\130  \rDamage Override Indicator"), 
            hitmarkers = self.groups.visuals:selectable("\v\239\153\136   \rHitmarkers", "Screen 2D", "World 3D"), 
            addons = self.groups.visuals:selectable("\v\239\151\189   \rAddons", "Disable foot shadows", "Disable use opens buy menu", "No sleeves", "Clear console on round start", "Proper skybox", "Disable ragdoll physics")
        };
        self.elements.screen_color = self.elements.hitmarkers:create():color_picker("\v\226\128\162  \r2D Color", color(255, 255, 255, 255));
        self.elements.screen_duration = self.elements.hitmarkers:create():slider("    \v\226\164\183  \rDuration", 1, 20, 1, nil, function(duration_value)
            return duration_value * 0.5 .. "s";
        end);
        self.elements.world_color = self.elements.hitmarkers:create():color_picker("\v\226\128\162  \r3D Color", {
            Simple = {
                color(255, 0, 0, 155)
            }, 
            Double = {
                color(0, 255, 255, 255), 
                color(0, 255, 0, 255)
            }
        });
        self.elements.world_duration = self.elements.hitmarkers:create():slider("    \v\226\164\183  \rDuration ", 1, 20, 10, nil, function(duration_value)
            return duration_value * 0.5 .. "s";
        end);
        self.elements.unlock_fakelatency:tooltip("Unlocks the fake latency setting from 100ms to 200ms.\n\nPreviously capped at 100ms by the Neverlose developer in older updates.\n\n\a{Small Text}Fun fact: If fake latency is set to 200ms, you can still backtrack an enemy up to 400ms.");
        self.elements.force_teamaimbot:tooltip("Forces the cheat to see teammates as enemies, making the aimbot shoot at them.");
        self.elements.freezetime_fakeduck:tooltip("Allows you to use fake duck at the start of the round during freeze time, since the Neverlose developer disabled fakeduck during that phase.");
        self.elements.custom_fakeduck:tooltip("Allows you to change the speed of fake duck.\n\n\a{Small Text}By default, the speed is set to a medium value by the Neverlose developer, but you can increase it to the maximum without affecting gameplay.");
        self.elements.interpolating:tooltip("Smooths all local player animations by mimicking one of the \a{Active Text}game\a96C83CFFsense \ranimation logics.");
        self.elements.leaning:tooltip("Increases the lean angle of the local player. Makes the player\226\128\153s model tilt more visibly.");
        self.elements.falling:tooltip("The higher the value, the less visible the normal jump animation will be \226\128\148 only the falling animation will be noticeable.");
        self.elements.walking:tooltip("\227\131\187\"Default\" won\226\128\153t affect the local player\226\128\153s leg animation.\n\n\227\131\187\"Force\" makes the walking animation play at any speed or condition while on the ground.\n\n\227\131\187\"Jitter\" enables slide walk and makes the legs rapidly switch between different positions.");
        self.elements.no_fall_damage:tooltip("Prevents you from taking fall damage.\n\n\a{Small Text}Works only on flat surfaces, since the first version of the Source engine doesn\226\128\153t allow accurate calculation of the remaining distance to the ground.");
        self.elements.fast_ladder:tooltip("Abuses the ladder climbing mechanic for you, doubling the speed of vertical movement on ladders.");
        self.elements.aspectratio:tooltip("Allows you to visually change the screen aspect ratio without modifying it in the game settings.");
        self.elements.viewmodel:tooltip("Allows you to set the viewmodel position freely.");
        self.elements.custom_fakeduck.scale:depend(self.elements.custom_fakeduck);
        self.elements.screen_color:depend({
            [1] = nil, 
            [2] = "Screen 2D", 
            [1] = self.elements.hitmarkers
        });
        self.elements.screen_duration:depend({
            [1] = nil, 
            [2] = "Screen 2D", 
            [1] = self.elements.hitmarkers
        });
        self.elements.world_color:depend({
            [1] = nil, 
            [2] = "World 3D", 
            [1] = self.elements.hitmarkers
        });
        self.elements.world_duration:depend({
            [1] = nil, 
            [2] = "World 3D", 
            [1] = self.elements.hitmarkers
        });
        self.elements.custom_scope.rotated:depend(self.elements.custom_scope);
        self.elements.custom_scope.size:depend(self.elements.custom_scope);
        self.elements.custom_scope.gap:depend(self.elements.custom_scope);
        self.elements.custom_scope.main_accent:depend(self.elements.custom_scope);
        self.elements.custom_scope.edge_accent:depend(self.elements.custom_scope);
        self.elements.skybox = self.elements.addons:create():combo("\v\226\128\162  \rSkybox", "Night", "Night (2)", "Night (Flat)", "Clouds", "Clouds (2)", "Clouds (Dark)", "Daylight", "Daylight (2)", "Baggage", "Tibet", "Canals", "Assault", "Vertigo", "Italy", "Aztec", "Monastery", "Gray", "Clear", "Cobblestone", "Rainy", "Dusty"):depend({
            [1] = nil, 
            [2] = "Proper skybox", 
            [1] = self.elements.addons
        });
        self.elements.allow_leaning_while_standing = self.elements.leaning:create():switch("\v\226\164\183  \rAllow Standing Leaning");
        self.elements.allow_leaning_while_standing:tooltip("Allows the cheat to play lean animations while you\226\128\153re standing still.");
        self.elements.earthquake = self.elements.leaning:create():switch("\v\226\164\183  \rEarthquake");
        self.elements.earthquake:tooltip("Shakes the local player\226\128\153s model based on the Leaning slider value.\n\n\a{Small Text}Higher values make the shake more noticeable.");
        self.elements.keep_model_transparency.scale:depend(self.elements.keep_model_transparency);
        self.elements.arrows_accent = self.elements.manual_arrows:create():color_picker("\v\226\128\162  \rAccent", color(255, 0, 0, 255)):depend(self.elements.manual_arrows);
        self.elements.arrows_font = self.elements.manual_arrows:create():combo("    \v\226\164\183  \rFont", "Default", "Pixel", "Console", "Bold", "Large"):depend(self.elements.manual_arrows);
        self.elements.arrows_forward = self.elements.manual_arrows:create():input("\v\226\128\162  \rForward", "^"):depend(self.elements.manual_arrows);
        self.elements.arrows_left = self.elements.manual_arrows:create():input("\v\226\128\162  \rLeft", "<"):depend(self.elements.manual_arrows);
        self.elements.arrows_right = self.elements.manual_arrows:create():input("\v\226\128\162  \rRight", ">"):depend(self.elements.manual_arrows);
        self.elements.allow_leaning_while_standing:depend({
            [1] = nil, 
            [2] = false, 
            [1] = self.elements.earthquake
        });
        self.elements.viewmodel.left_hand:depend({
            [1] = nil, 
            [2] = "Right", 
            [1] = self.elements.viewmodel.main_hand
        }):tooltip("Knife will be in left hand when you take it out.");
        self.elements.viewmodel.right_hand:depend({
            [1] = nil, 
            [2] = "Left", 
            [1] = self.elements.viewmodel.main_hand
        }):tooltip("Knife will be in right hand when you take it out.");
        self.elements.viewmodel.main_hand:tooltip("Allows you to choose your hand side \226\128\148 right-handed or left-handed.");
        self.elements.viewmodel.csco_roll:tooltip("Enables first-person screen leaning animation, similar to the one in the Classic Offensive mod for CS:GO.");
        self.elements.manual_arrows:tooltip("Shows arrows for your selected\nAnti Aim manual direction.");
        self.elements.keep_model_transparency:tooltip("Smoothly fades the local player\226\128\153s model when scoping in, out, and between shots \226\128\148 mimicking the \a{Active Text}game\a96C83CFFsense \reffect.");
        self.elements.custom_scope:tooltip("Changes black scope lines to custom ones with your accent color, size, and gap.");
        self.elements.damage_indicator:tooltip("Displays min. damage indicator near the crosshair when overridden.\n\n\a{Small Text}Requires 'Show in Hotkeys' to be turned on.");
        self.elements.hitmarkers:tooltip("Shows hit markers either on the screen (2D) or at the hit location (3D), depending on the selected type.\n\n\a{Small Text}You can enable both types at the same time.");
        self.elements.screen_duration:tooltip("Controls how many seconds the hit marker stays visible on the screen.");
        self.elements.world_duration:tooltip("Controls how many seconds the hit marker stays visible on the screen.");
        self.elements.addons:tooltip("\227\131\187\"Disable foot shadows\" turns off foot shadows under the local player.\n\n\227\131\187\"Disable use opens buy menu\" disables the use key (E) from opening the buy menu in the buy zone.\n\n\227\131\187\"No sleeves\" removes first-person sleeves on agents that have them.\n\n\227\131\187\"Clear console on round start\" clears the console at round start so you don\226\128\153t have to manually do it.\n\n\227\131\187\"Proper skybox\" restores props to the skybox, making the game look nicer. \a{Small Text}(May reduce FPS by 50\226\128\147150 due to extra prop rendering.)\r\n\n\227\131\187\"Disable ragdoll physics\" turns off ragdoll physics; dead players show a ghost-like animation instead.");
        self.elements.clientside_nickname:tooltip("Allows you to hide your real nickname on your screen when recording video.");
        self.aspect_ratio_ratios = {
            [161] = "  16:10  ", 
            [177] = "  16:9  ", 
            [125] = "  5:4  ", 
            [150] = "  3:2  ", 
            [133] = "  4:3  "
        };
        self.itter = 0;
        for aspectratio_key, aspectratio_label in pairs(self.aspect_ratio_ratios) do
            self.itter = self.itter + 1;
            do
                local aspectratio_value = aspectratio_key;
                self.but = self.elements.aspectratio:create():button(aspectratio_label, function()
                    self.other.elements.aspectratio.scale:set(aspectratio_value);
                end);
            end;
        end;
    end
}):struct("avoid_backstab")({
    reference = pui.find("Aimbot", "Anti Aim", "Angles", "Yaw", "Avoid Backstab"), 
    invoke = function(self)
        local function on_toggle(toggle)
            self.reference:override(toggle:get());
        end;
        self.antiaim.elements.options_table.avoid_backstab:set_callback(on_toggle, true);
    end
}):struct("csco_roll")({
    target_roll = 0, 
    current_roll = 0, 
    on_createmove = function(self, cmd)
        self.target_roll = 0;
        if cmd.in_moveleft and not cmd.in_moveright then
            self.target_roll = -0.5;
        elseif cmd.in_moveright and not cmd.in_moveleft then
            self.target_roll = 0.5;
        end;
        local lerp_amount = 6 * globals.frametime;
        self.current_roll = self.current_roll + (self.target_roll - self.current_roll) * lerp_amount;
    end, 
    on_override_view = function(self, view)
        view.view.z = self.current_roll;
    end, 
    init = function(self)
        local function on_createmove(cmd)
            self:on_createmove(cmd);
        end;
        local function on_override_view(view)
            self:on_override_view(view);
        end;
        local function on_toggle(toggle)
            events.createmove(on_createmove, toggle:get());
            events.override_view(on_override_view, toggle:get());
        end;
        self.other.elements.viewmodel.csco_roll:set_callback(on_toggle, true);
    end
}):struct("tweaks")({
    fs_ref = pui.find("Aimbot", "Anti Aim", "Angles", "Freestanding"), 
    lag_option_ref = pui.find("Aimbot", "Ragebot", "Main", "Double Tap", "Lag Options"), 
    cached_target_tick = -1,
    cached_target_result = false,
    has_aimbot_targets = function(self)
        if self.cached_target_tick == globals.tickcount then
            return self.cached_target_result;
        end;
        local player_resource = entity.get_player_resource();
        if player_resource == nil then
            self.cached_target_tick = globals.tickcount;
            self.cached_target_result = false;
            return false;
        end;
        for player_index = 1, globals.max_players do
            local player = entity.get(player_index);
            if player ~= nil and player_resource.m_bConnected[player_index] and player:is_enemy() and player:is_alive() then
                self.cached_target_tick = globals.tickcount;
                self.cached_target_result = true;
                return true;
            end;
        end;
        self.cached_target_tick = globals.tickcount;
        self.cached_target_result = false;
        return false;
    end, 
    should_activate = function(_, condition_index, is_warmup, has_targets)
        if condition_index == 1 then
            return is_warmup;
        elseif condition_index == 2 then
            return not has_targets;
        else
            return false;
        end;
    end, 
    calculate_offset = function(_, yaw_type, speed, range, left_offset, right_offset)
        if yaw_type == "Spin" then
            return -math.fmod(globals.curtime * (speed * 360), range * 2) + range;
        elseif yaw_type == "Distortion" then
            return math.sin(globals.curtime * speed) * range;
        else
            return globals.realtime % 0.2 >= 0.1 and left_offset or right_offset;
        end;
    end, 
    createmove = function(self, cmd)
        local local_player = entity.get_local_player();
        if not local_player or not local_player:is_alive() then
            return;
        else
            local active_tweaks = self.antiaim.elements.options_table.tweaks:get() or {};
            local is_warmup = entity.get_game_rules().m_bWarmupPeriod;
            local has_warmup_tweak = false;
            local has_no_enemies_tweak = false;
            for _, tweak_name in ipairs(active_tweaks) do
                if tweak_name == "Warmup" then
                    has_warmup_tweak = true;
                elseif tweak_name == "No Enemies" then
                    has_no_enemies_tweak = true;
                end;
            end;
            local has_targets = has_no_enemies_tweak and self:has_aimbot_targets() or false;
            local should_apply = false;
            if has_warmup_tweak then
                should_apply = is_warmup;
            end;
            if not should_apply and has_no_enemies_tweak then
                should_apply = not has_targets;
            end;
            if should_apply then
                self.lag_option_ref:override("On Peek");
                cmd.force_defensive = false;
                local pitch_override = ({
                    Disabled = "Disabled", 
                    Up = "Fake Up", 
                    Down = "Down"
                })[self.antiaim.elements.options_table.tweaks_pitch:get()];
                self.references.antiaim.angles.pitch:override(pitch_override);
                local yaw_offset = self:calculate_offset(self.antiaim.elements.options_table.tweaks_yaw_type:get(), self.antiaim.elements.options_table.tweaks_speed:get(), self.antiaim.elements.options_table.tweaks_range:get(), self.antiaim.elements.options_table.tweaks_left_offset:get(), (self.antiaim.elements.options_table.tweaks_right_offset:get()));
                self.references.antiaim.angles.extract_yaw.offset:override(yaw_offset);
                self.references.antiaim.angles.extract_modifier.mode:override("Disabled");
                self.references.antiaim.angles.extract_desync.switch:override(false);
                self.fs_ref:override(false);
            end;
            return;
        end;
    end, 
    init = function(self)
        local function on_createmove(cmd)
            self:createmove(cmd);
        end;
        local function on_toggle(selected_tweaks)
            if #selected_tweaks:get() > 0 then
                events.createmove:set(on_createmove);
            else
                events.createmove:unset(on_createmove);
            end;
        end;
        self.antiaim.elements.options_table.tweaks:set_callback(on_toggle, true);
    end
}):struct("safe_head")({
    height = function(_)
        local local_player = entity.get_local_player();
        local threat = entity.get_threat(false);
        local threat_origin = threat ~= nil and threat:get_origin() or vector();
        return local_player:get_origin().z - 35 > threat_origin.z + 0;
    end, 
    check = function(self)
        if self.antiaim.elements.manual_yaw:get() ~= "Disabled" or self.antiaim.elements.freestanding:get() then
            return;
        else
            local local_player = entity.get_local_player();
            if not local_player or not local_player:is_alive() then
                return;
            elseif entity.get_threat(true) == nil then
                return;
            else
                local weapon = local_player:get_player_weapon();
                if weapon == nil then
                    return;
                else
                    local weapon_class = weapon:get_classname();
                    local player_state = self.localplayer:state();
                    local has_height_advantage = self:height();
                    if self.antiaim.elements.options_table.safe_head:get(1) and has_height_advantage and player_state == 1 or self.antiaim.elements.options_table.safe_head:get(2) and has_height_advantage and (player_state == 4 or player_state == 5) or self.antiaim.elements.options_table.safe_head:get(3) and player_state == 7 and (weapon_class == "CKnife" or weapon_class == "CWeaponTaser") then
                        self.references.antiaim.angles.extract_yaw.offset:override(30);
                        self.references.antiaim.angles.extract_modifier.offset:override(0);
                        self.references.antiaim.angles.extract_desync.switch:override(true);
                        self.references.antiaim.angles.extract_desync.left_limit:override(60);
                        self.references.antiaim.angles.extract_desync.right_limit:override(60);
                        rage.antiaim:inverter(false);
                    end;
                    return;
                end;
            end;
        end;
    end, 
    init = function(self)
        local function check_safe_head()
            self:check();
        end;
        local function on_toggle(selected_states)
            if #selected_states:get() > 0 then
                events.createmove:set(check_safe_head);
            else
                events.createmove:unset(check_safe_head);
            end;
        end;
        self.antiaim.elements.options_table.safe_head:set_callback(on_toggle, true);
    end
}):struct("log_events")({
    aim_fire = 0, 
    logs_ref = pui.find("Miscellaneous", "Main", "Other", "Log Events"), 
    nade_type = {
        hegrenade = "Naded", 
        knife = "Knifed", 
        inferno = "Burned"
    }, 
    console_print = function(self, message)
        local prefix_hex = self.other.elements.log_events.prefix_accent:get():to_hex();
        local prefix_input = self.other.elements.log_events.prefix:get();

        if prefix_input:match("^%s*$") then
            print_raw(message);
            common.add_event(message, "check");
            return;
        end;

        local prefix_options = {};
        local prefix_words = {};
        for word in prefix_input:gmatch("%S+") do
            if word == "nh" then
                prefix_options.use_hex = false;
            elseif word == "nb" then
                prefix_options.use_brackets = false;
            elseif word == "np" then
                prefix_options.use_prefix = false;
            elseif word:match("p=") then
                prefix_options.custom_prefix = word:match("p=(.+)");
            elseif word:match("b=") then
                prefix_options.bracket_type = word:match("b=(.+)");
            else
                table.insert(prefix_words, word);
            end;
        end;
        local default_prefix_options = {
            custom_prefix = "Nyanza",
            use_prefix = true,
            use_brackets = true,
            bracket_type = "[]",
            use_hex = true
        };
        for option_name, default_value in pairs(default_prefix_options) do
            if prefix_options[option_name] == nil then
                prefix_options[option_name] = default_value;
            end;
        end;
        local formatted_prefix = "";
        if prefix_options.use_prefix then
            local custom_prefix = prefix_options.custom_prefix;
            if prefix_options.use_hex then
                custom_prefix = "\a" .. prefix_hex .. custom_prefix .. "\aDEFAULT";
            end;
            if prefix_options.use_brackets then
                formatted_prefix = prefix_options.bracket_type:sub(1, 1) .. custom_prefix .. prefix_options.bracket_type:sub(2, 2);
            else
                formatted_prefix = custom_prefix;
            end;
        end;
        if formatted_prefix ~= "" then
            print_raw(string.format("%s %s", formatted_prefix, message));
        else
            print_raw(message);
        end;
        common.add_event(message, "check");
    end, 
    on_aim_fire = function(self, _)
        self.aim_fire = globals.server_tick;
    end, 
    aim_ack = function(self, event)
        local delay_ticks = self.aim_fire ~= 0 and math.max(globals.server_tick - self.aim_fire - 1, 0) or 0;
        self.aim_fire = 0;
        local target = event.target;
        local hitgroup_names = {
            [0] = "generic", 
            [1] = "head", 
            [2] = "chest", 
            [3] = "stomach", 
            [4] = "left arm", 
            [5] = "right arm", 
            [6] = "left leg", 
            [7] = "right leg", 
            [8] = "neck", 
            [9] = "generic", 
            [10] = "gear"
        };
        local hit_state = event.state;
        local target_name = target:get_name();
        local target_health = target.m_iHealth;
        local backtrack_ticks = event.backtrack;
        local hitchance = event.hitchance;
        local damage = event.damage;
        local wanted_damage = event.wanted_damage;
        local actual_hitgroup = hitgroup_names[event.hitgroup] or "body";
        local wanted_hitgroup = hitgroup_names[event.wanted_hitgroup] or "body";
        local accent_hex = self.other.elements.log_events.main_accent:get():to_hex();
        local prefix_hex = self.other.elements.log_events.prefix_accent:get():to_hex();
        if not target then
            return;
        end;
        if hit_state == "correction" or hit_state == "backtrack failure" then
            hit_state = "?";
        end;
        if not hit_state then
            local killed = target_health <= 0;
            local action_word = killed and "Killed" or "Hit";
            local full_msg = string.format(
                "\a%s%s \a%s%s%s \aDEFAULT's \a%s%s\aDEFAULT%s for \a%s%d\aDEFAULT%s damage [hc: \a%s%d%%\aDEFAULT \a898989FF\194\183\aDEFAULT bt: \a%s%st\aDEFAULT]%s",
                killed and prefix_hex or "C6CBD1FF", action_word,
                accent_hex, target_name,
                target_health > 0 and string.format("\aDEFAULT(\aC6CBD1FF%shp\aDEFAULT)", target_health) or "",
                accent_hex, actual_hitgroup,
                wanted_hitgroup ~= actual_hitgroup and string.format("(\aC6CBD1FF%s\aDEFAULT)", wanted_hitgroup) or "",
                accent_hex, damage,
                wanted_damage ~= damage and string.format("(\aC6CBD1FF%d\aDEFAULT)", wanted_damage) or "",
                accent_hex, hitchance,
                accent_hex, backtrack_ticks,
                delay_ticks ~= 0 and string.format(" \aDEFAULT(delay=\a%s%.0fms\aDEFAULT)", accent_hex, to_time(delay_ticks) * 1000) or ""
            );
            self:console_print(full_msg);
        else
            local full_msg = string.format(
                "\aC6CBD1FFMissed \a%s%s\aDEFAULT's \a%s%s \aDEFAULTdue to \a%s%s\aDEFAULT [hc: \a%s%d%% \a898989FF\194\183\aDEFAULT bt: \a%s%dt\aDEFAULT] [damage: \a%s%shp\aDEFAULT]",
                accent_hex, target_name, accent_hex, wanted_hitgroup,
                accent_hex, hit_state, accent_hex, hitchance,
                accent_hex, backtrack_ticks, accent_hex, wanted_damage
            );
            self:console_print(full_msg);
        end;
    end, 
    player_hurt = function(self, event)
        local local_player = entity.get_local_player();
        local victim = entity.get(event.userid, true);
        local attacker = entity.get(event.attacker, true);
        local accent_hex = self.other.elements.log_events.main_accent:get():to_hex();
        if victim == local_player or attacker ~= local_player or self.nade_type[event.weapon] == nil then
            return;
        else
            self:console_print(string.format("\aC6CBD1FF%s \a%s%s%s \aDEFAULTfor \a" .. accent_hex .. "%s \aDEFAULTdamage", self.nade_type[event.weapon], accent_hex, victim:get_name(), event.health > 0 and string.format("\aDEFAULT(\aC6CBD1FF%shp\aDEFAULT)", event.health) or "", event.dmg_health));
            return;
        end;
    end, 
    item_purchase = function(self, event)
        local buyer = entity.get(event.userid, true);
        local accent_hex = self.other.elements.log_events.main_accent:get():to_hex();
        if buyer == nil or not buyer:is_enemy() then
            return;
        else
            local weapon_name = event.weapon;
            if weapon_name == "weapon_unknown" then
                return;
            else
                local weapon_names = {
                    weapon_c4 = "C4", 
                    weapon_glock = "Glock-18", 
                    weapon_tablet = "Tablet", 
                    weapon_knife_gypsy_jackknife = "Navaja Knife", 
                    weapon_healthshot = "Medi-Shot", 
                    weapon_diversion = "Diversion Device", 
                    weapon_bumpmine = "Bump Mine", 
                    weapon_tagrenade = "Tag", 
                    weapon_breachcharge = "Breach Charge", 
                    weapon_taser = "Zeus X27", 
                    weapon_snowball = "Snowball", 
                    weapon_hammer = "Hammer", 
                    weapon_spanner = "Wrench", 
                    weapon_axe = "Axe", 
                    weapon_fists = "Fists", 
                    weapon_knife_ursus = "Ursus Knife", 
                    weapon_elite = "Dual Berettas", 
                    weapon_knife_stiletto = "Stiletto Knife", 
                    weapon_knife_widowmaker = "Talon Knife", 
                    weapon_knife_survival_bowie = "Bowie Knife", 
                    weapon_incgrenade = "Molotov", 
                    weapon_knife_push = "Shadow Daggers", 
                    weapon_molotov = "Molotov", 
                    weapon_knife_falchion = "Falchion Knife", 
                    weapon_smokegrenade = "Smoke", 
                    weapon_knife_butterfly = "Butterfly Knife", 
                    weapon_flashbang = "Flashbang", 
                    weapon_knife_tactical = "Huntsman Knife", 
                    weapon_decoy = "Decoy", 
                    weapon_knife_gut = "Gut Knife", 
                    weapon_hegrenade = "HE", 
                    weapon_knife_flip = "Flip Knife", 
                    item_heavyassaultsuit = "Heavy Assault Suit", 
                    weapon_knife_karambit = "Karambit", 
                    item_cutters = "Rescue Kit", 
                    weapon_knife_m9_bayonet = "M9 Bayonet", 
                    item_defuser = "Defuse Kit", 
                    weapon_bayonet = "Bayonet", 
                    item_kevlar = "Kevlar", 
                    weapon_shield = "Ballistic Shield", 
                    weapon_knife_ghost = "Spectral Shiv", 
                    weapon_knifegg = "Golden Knife", 
                    weapon_knife_t = "T Knife", 
                    weapon_knife = "Ct Knife", 
                    weapon_negev = "Negev", 
                    weapon_m249 = "M249", 
                    weapon_scar20 = "Scar-20", 
                    weapon_g3sg1 = "G3sg1", 
                    weapon_awp = "Awp", 
                    weapon_ssg08 = "Ssg 08", 
                    weapon_aug = "Aug", 
                    weapon_m4a4 = "M4a4", 
                    weapon_m4a1_silencer = "M4a1-s", 
                    weapon_famas = "Famas", 
                    weapon_sg556 = "Sg 553", 
                    weapon_ak47 = "Ak-47", 
                    weapon_galilar = "Galil Ar", 
                    weapon_mp5sd = "Mp5-SD", 
                    weapon_mp9 = "Mp9", 
                    weapon_bizon = "PP-Bizon", 
                    weapon_p90 = "P90", 
                    weapon_ump45 = "Ump-45", 
                    weapon_mp7 = "Mp7", 
                    weapon_mac10 = "Mac-10", 
                    weapon_mag7 = "Mag-7", 
                    weapon_sawedoff = "Sawed-Off", 
                    weapon_xm1014 = "Xm1014", 
                    weapon_nova = "Nova", 
                    weapon_fiveseven = "Five-Seven", 
                    weapon_hkp2000 = "P2000", 
                    weapon_usp_silencer = "Usp-s", 
                    weapon_revolver = "R8 Revolver", 
                    weapon_deagle = "Desert Eagle", 
                    weapon_cz75a = "Cz75-auto", 
                    weapon_tec9 = "Tec-9", 
                    weapon_p250 = "P250", 
                    item_assaultsuit = "Kevlar + Helmet"
                };
                local function format_weapon_name(weapon_name)
                    return weapon_names[weapon_name] or weapon_name:gsub("^weapon_", ""):gsub("^item_", ""):gsub("_", " "):gsub(" ar$", ""):gsub(" m4a1", "m4a1");
                end;
                local buyer_name = buyer:get_name();
                self:console_print(string.format("\a%s%s \aDEFAULTbought \a%s%s\aDEFAULT", accent_hex, buyer_name, accent_hex, format_weapon_name(weapon_name)));
                return;
            end;
        end;
    end, 
    init = function(self)
        self.logs_ref:override("");
        local function on_aim_fire()
            self:on_aim_fire();
        end;
        local function on_aim_ack(event)
            self:aim_ack(event);
        end;
        local function on_player_hurt(event)
            self:player_hurt(event);
        end;
        local function on_item_purchase(event)
            self:item_purchase(event);
        end;
        local function on_damage_toggle(toggle)
            events.aim_fire(on_aim_fire, toggle:get());
            events.aim_ack(on_aim_ack, toggle:get());
            events.player_hurt(on_player_hurt, toggle:get());
        end;
        local function on_purchase_toggle(toggle)
            events.item_purchase(on_item_purchase, toggle:get());
        end;
        self.other.elements.log_events.damage_dealt:set_callback(on_damage_toggle, true);
        self.other.elements.log_events.purchases:set_callback(on_purchase_toggle, true);
    end
}):struct("manual_arrows")({
    padding = 40, 
    color_disabled = color(0, 0, 0, 127), 
    screen = render.screen_size(), 
    center = vector(0, 0), 
    big_font = render.load_font("museo900", 20, "ad"), 
    cached_font = nil, 
    cached_arrow_text = nil, 
    cached_arrow_size = nil, 
    get_arrow_size = function(self, font, arrow_text)
        if self.cached_font ~= font or self.cached_arrow_text ~= arrow_text or self.cached_arrow_size == nil then
            self.cached_font = font;
            self.cached_arrow_text = arrow_text;
            self.cached_arrow_size = render.measure_text(font, "", arrow_text);
        end;
        return self.cached_arrow_size;
    end, 
    render = function(self)
        local local_player = entity.get_local_player();
        if not local_player or not local_player:is_alive() then
            return;
        else
            local manual_direction = self.antiaim.elements.manual_yaw:get();
            local accent_color = self.other.elements.arrows_accent:get() or color(255, 255, 255, 255);
            local font = ({
                Bold = 4, 
                Console = 3, 
                Pixel = 2, 
                Default = 1, 
                Large = self.big_font
            })[self.other.elements.arrows_font:get()] or "Custom";
            local arrow_text = nil;
            local arrow_position = nil;
            if manual_direction == "Left" then
                arrow_text = self.other.elements.arrows_left:get();
                local arrow_size = self:get_arrow_size(font, arrow_text);
                arrow_position = vector(self.center.x - self.padding - arrow_size.x, self.center.y - arrow_size.y * 0.5);
            elseif manual_direction == "Right" then
                arrow_text = self.other.elements.arrows_right:get();
                local arrow_size = self:get_arrow_size(font, arrow_text);
                arrow_position = vector(self.center.x + self.padding, self.center.y - arrow_size.y * 0.5);
            elseif manual_direction == "Forward" then
                arrow_text = self.other.elements.arrows_forward:get();
                local arrow_size = self:get_arrow_size(font, arrow_text);
                arrow_position = vector(self.center.x - arrow_size.x * 0.5, self.center.y - self.padding - arrow_size.y);
            else
                return;
            end;
            local pulse = math.abs(math.sin(globals.realtime * 1));
            local red, green, blue, alpha = accent_color:unpack();
            local pulse_alpha = 0.5 + 0.5 * pulse;
            local animated_color = color(red, green, blue, alpha * pulse_alpha);
            render.text(font, arrow_position, animated_color, "a", arrow_text);
            return;
        end;
    end, 
    init = function(self)
        self.center = vector(self.screen.x * 0.5, self.screen.y * 0.5);
        local function render_arrows()
            self:render();
        end;
        local function on_toggle(toggle)
            events.render(render_arrows, toggle:get());
        end;
        self.other.elements.manual_arrows:set_callback(on_toggle, true);
    end
}):struct("fast_ladder")({
    createmove = function(_, cmd)
        local local_player = entity.get_local_player();
        if not local_player or not local_player:is_alive() then
            return;
        elseif local_player.m_MoveType ~= 9 then
            return;
        else
            cmd.view_angles.y = math.floor(0.5 + cmd.view_angles.y);
            cmd.view_angles.z = 0;
            if cmd.forwardmove > 0 then
                cmd.view_angles.x = 89;
                cmd.in_moveright = 1;
                cmd.in_moveleft = 0;
                cmd.in_forward = 0;
                cmd.in_back = 1;
                if cmd.sidemove == 0 then
                    cmd.view_angles.y = cmd.view_angles.y + 90;
                end;
                if cmd.sidemove < 0 then
                    cmd.view_angles.y = cmd.view_angles.y + 150;
                end;
                if cmd.sidemove > 0 then
                    cmd.view_angles.y = cmd.view_angles.y + 30;
                end;
            elseif cmd.forwardmove < 0 then
                cmd.view_angles.x = 89;
                cmd.in_moveleft = 1;
                cmd.in_moveright = 0;
                cmd.in_forward = 1;
                cmd.in_back = 0;
                if cmd.sidemove == 0 then
                    cmd.view_angles.y = cmd.view_angles.y + 90;
                end;
                if cmd.sidemove > 0 then
                    cmd.view_angles.y = cmd.view_angles.y + 150;
                end;
                if cmd.sidemove < 0 then
                    cmd.view_angles.y = cmd.view_angles.y + 30;
                end;
            end;
            return;
        end;
    end, 
    init = function(self)
        local function on_createmove(cmd)
            self:createmove(cmd);
        end;
        local function on_toggle(toggle)
            events.createmove(on_createmove, toggle:get());
        end;
        self.other.elements.fast_ladder:set_callback(on_toggle, true);
    end
}):struct("no_fall_damage")({
    no_fall_damage = false, 
    should_jump = false, 
    last_no_fall_damage_state = false, 
    trace = function(_, distance)
        local local_player = entity.get_local_player();
        return utils.trace_line(local_player:get_origin(), local_player:get_origin() + vector(0, 0, -distance), local_player).fraction < 1;
    end, 
    createmove = function(self, cmd)
        local local_player = entity.get_local_player();
        if not local_player or not local_player:is_alive() then
            return;
        else
            self.velocity_z = local_player.m_vecVelocity.z;
            if self.velocity_z > -580 then
                return;
            else
                self.new_state = self.velocity_z < -580 and not self:trace(15);
                if self.new_state ~= self.last_no_fall_damage_state then
                    self.no_fall_damage = self.new_state;
                    self.last_no_fall_damage_state = self.new_state;
                end;
                if self.velocity_z < -580 then
                    cmd.in_duck = self.no_fall_damage and 1 or 0;
                end;
                return;
            end;
        end;
    end, 
    init = function(self)
        local function on_createmove(cmd)
            self:createmove(cmd);
        end;
        local function on_toggle(toggle)
            events.createmove(on_createmove, toggle:get());
        end;
        self.other.elements.no_fall_damage:set_callback(on_toggle, true);
    end
}):struct("force_break_lc")({
    lag_option_ref = pui.find("Aimbot", "Ragebot", "Main", "Double Tap", "Lag Options"), 
    hide_shots_ref = pui.find("Aimbot", "Ragebot", "Main", "Hide Shots", "Options"), 
    update = function(self, cmd)
        local local_player = entity.get_local_player();
        if not local_player or not local_player:is_alive() then
            return;
        else
            local weapon = local_player:get_player_weapon();
            if not weapon then
                return;
            else
                local weapon_class = weapon:get_classname();
                if self.antiaim.elements.disable_lc_grenade:get() and weapon_class:find("Grenade") then
                    self.lag_option_ref:override("On Peek");
                    self.hide_shots_ref:set("Favor Fire Rate");
                    return;
                else
                    self.hide_shots_ref:override(self.antiaim.elements.hide_shots:get());
                    local state_index, team_index = self.localplayer:state(cmd);
                    local state_config = self.antiaim.data[state_index] and self.antiaim.data[state_index][team_index];
                    if not state_config then
                        self.lag_option_ref:override("On Peek");
                        return;
                    else
                        if self.antiaim.elements.force_break_lc:get(state_index) then
                            if state_config.tickbase:get() ~= "Neverlose" then
                                self.lag_option_ref:override("On Peek");
                                if state_config.tickbase_randomize:get() then
                                    if state_config.tickbase_rndm_type:get() == "Default" then
                                        local min_tickbase = state_config.tickbase_rndm:get();
                                        local max_tickbase = state_config.tickbase_rndm_2:get();
                                        cmd.force_defensive = cmd.command_number % math.random(min_tickbase, max_tickbase) == 0;
                                    else
                                        local slider_count = state_config.tickbase_sliders:get();
                                        if slider_count > 0 then
                                            local selected_tickbase = state_config["tickbase_" .. math.random(1, slider_count)]:get();
                                            cmd.force_defensive = cmd.command_number % selected_tickbase == 0;
                                        end;
                                    end;
                                else
                                    cmd.force_defensive = cmd.command_number % state_config.tickbase_choke:get() == 0;
                                end;
                            else
                                self.lag_option_ref:override("Always on");
                            end;
                        else
                            self.lag_option_ref:override("On Peek");
                        end;
                        return;
                    end;
                end;
            end;
        end;
    end, 
    init = function(self)
        local function on_createmove(cmd)
            self:update(cmd);
        end;
        events.createmove(on_createmove);
    end
}):struct("player_animations")({
    walk_directory_ref = pui.find("Aimbot", "Anti Aim", "Misc", "Leg Movement"), 
    smoothed_pose_p = {}, 
    smoothed_layers = {}, 
    get_animation_layers = function(_, local_player)
        return ffi.cast("CAnimationLayer**", ffi.cast("uintptr_t", local_player[0]) + 10640)[0];
    end, 
    update = function(self)
        for pose_index = 0, 12 do
            self.smoothed_pose_p[pose_index] = 0;
            self.smoothed_layers[pose_index] = 0;
        end;
        self.override_animations = function()
            local local_player = entity.get_local_player();
            if not local_player or not local_player:is_alive() then
                return;
            else
                local animation_layers = self:get_animation_layers(local_player);
                local leaning_layer = animation_layers[12];
                local velocity = local_player.m_vecVelocity:length();
                local leaning_amount = self.other.elements.leaning:get();
                local earthquake_enabled = self.other.elements.earthquake:get();
                local allow_standing_lean = self.other.elements.allow_leaning_while_standing:get();
                local falling_amount = self.other.elements.falling:get();
                local walking_mode = self.other.elements.walking:get();
                local interpolation_amount = self.other.elements.interpolating:get();
                if leaning_amount ~= 0 then
                    if not earthquake_enabled then
                        if allow_standing_lean then
                            leaning_layer.m_flWeight = leaning_amount / 100;
                        elseif not allow_standing_lean and velocity > 3 then
                            leaning_layer.m_flWeight = leaning_amount / 100;
                        end;
                    else
                        leaning_layer.m_flWeight = math.random(0, 10) / 10;
                    end;
                end;
                if falling_amount ~= 0 then
                    local_player.m_flPoseParameter[6] = falling_amount / 10;
                end;
                if walking_mode == 1 then
                    self.walk_directory_ref:override("Walking");
                    local_player.m_flPoseParameter[7] = 0;
                elseif walking_mode == 2 then
                    self.walk_directory_ref:override("Sliding");
                    if globals.tickcount % 4 > 1 then
                        local_player.m_flPoseParameter[0] = 1;
                        local_player.m_flPoseParameter[1] = 1;
                        local_player.m_flPoseParameter[7] = 1;
                    end;
                else
                    self.walk_directory_ref:override();
                end;
                if interpolation_amount > 0 then
                    local smoothing_factor = globals.tickinterval * interpolation_amount;
                    for pose_index = 0, 12 do
                        self.smoothed_pose_p[pose_index] = smoothing_factor * self.smoothed_pose_p[pose_index] + (1 - smoothing_factor) * local_player.m_flPoseParameter[pose_index];
                        local_player.m_flPoseParameter[pose_index] = self.smoothed_pose_p[pose_index];
                    end;
                    for layer_index = 0, 12 do
                        local animation_layer = animation_layers[layer_index];
                        self.smoothed_layers[layer_index] = smoothing_factor * self.smoothed_layers[layer_index] + (1 - smoothing_factor) * animation_layer.m_flWeight;
                        animation_layer.m_flWeight = self.smoothed_layers[layer_index];
                    end;
                end;
                return;
            end;
        end;
        events.post_update_clientside_animation(self.override_animations);
    end
}):struct("freezetime_fakeduck")({
    cnt = 0, 
    ready = false, 
    fakeduck_ref = pui.find("Aimbot", "Anti Aim", "Misc", "Fake Duck"), 
    dt_ref = pui.find("Aimbot", "Ragebot", "Main", "Double Tap"), 
    hs_ref = pui.find("Aimbot", "Ragebot", "Main", "Hide Shots"), 
    createmove = function(self, cmd)
        local local_player = entity.get_local_player();
        if not local_player or not local_player:is_alive() then
            return;
        else
            local game_rules = entity.get_game_rules();
            if not game_rules.m_bFreezePeriod == true then
                self.dt_ref:override();
                self.hs_ref:override();
                return;
            else
                if game_rules.m_bFreezePeriod == true and self.fakeduck_ref:get() then
                    self.dt_ref:override(false);
                    self.hs_ref:override(false);
                    cmd.send_packet = false;
                    if self.cnt % 14 == 0 then
                        self.ready = true;
                    elseif self.cnt % 14 == 6 then
                        cmd.send_packet = true;
                    elseif self.cnt % 14 == 7 then
                        self.ready = false;
                    end;
                    if self.ready then
                        cmd.in_duck = true;
                    else
                        cmd.in_duck = false;
                    end;
                    self.cnt = self.cnt + 1;
                else
                    self.dt_ref:override();
                    self.hs_ref:override();
                    self.ready = false;
                    self.cnt = 0;
                end;
                return;
            end;
        end;
    end, 
    override_view = function(self, view)
        local local_player = entity.get_local_player();
        if not local_player or not local_player:is_alive() then
            return;
        else
            local game_rules = entity.get_game_rules();
            if not game_rules.m_bFreezePeriod == true then
                return;
            else
                if game_rules.m_bFreezePeriod == true and self.fakeduck_ref:get() then
                    view.camera.z = local_player:get_origin().z + 64;
                end;
                return;
            end;
        end;
    end, 
    init = function(self)
        local function on_createmove(cmd)
            self:createmove(cmd);
        end;
        local function on_override_view(view)
            self:override_view(view);
        end;
        local function on_toggle(toggle)
            events.createmove(on_createmove, toggle:get());
            events.override_view(on_override_view, toggle:get());
        end;
        self.other.elements.freezetime_fakeduck:set_callback(on_toggle, true);
    end
}):struct("fakeduck_speed")({
    fakeduck_ref = pui.find("Aimbot", "Anti Aim", "Misc", "Fake Duck"), 
    createmove_run = function(self, cmd)
        if not self.fakeduck_ref:get() then
            return;
        else
            local local_player = entity.get_local_player();
            if not local_player or not local_player:is_alive() then
                return;
            else
                local velocity = local_player.m_vecVelocity;
                if math.abs(velocity.y) > 10 or math.abs(velocity.x) > 10 then
                    local move_direction = vector(cmd.forwardmove, cmd.sidemove);
                    if move_direction:length() > 0 then
                        move_direction:normalize();
                        local speed_scale = self.other.elements.custom_fakeduck.scale:get();
                        cmd.forwardmove = move_direction.x * speed_scale;
                        cmd.sidemove = move_direction.y * speed_scale;
                    end;
                end;
                return;
            end;
        end;
    end, 
    init = function(self)
        local function on_createmove_run(cmd)
            self:createmove_run(cmd);
        end;
        local function on_toggle(toggle)
            events.createmove_run(on_createmove_run, toggle:get());
        end;
        self.other.elements.custom_fakeduck:set_callback(on_toggle, true);
    end
}):struct("hitmarkers")({
    screen_duration = 1, 
    center_y = 0, 
    center_x = 0, 
    world_fade_time = 0.25, 
    world_wait_time = 5, 
    screen_wait_time = 0.25, 
    screen_active = false, 
    screen_fade_time = 0.25, 
    hit_markers = {}, 
    screen = render.screen_size(), 
    init = function(self)
        self.center_x = self.screen.x / 2;
        self.center_y = self.screen.y / 2;
        local function render_screen_hitmarker()
            self:draw_hit_indicator();
        end;
        local function render_world_hitmarkers()
            self:draw_hit_markers();
        end;
        local function on_toggle(selected_modes)
            events.render(render_screen_hitmarker, selected_modes:get(1) and true or false);
            events.render(render_world_hitmarkers, selected_modes:get(2) and true or false);
        end;
        self.other.elements.hitmarkers:set_callback(on_toggle, true);
        events.round_start(function()
            self.hit_markers = {};
            self.screen_active = false;
        end);
        events.player_spawned(function(event)
            if entity.get_local_player() == entity.get(event.userid, true) then
                self.screen_active = false;
            end;
        end);
        events.aim_ack(function(event)
            self.hit_markers[#self.hit_markers + 1] = {
                fade_time = 1, 
                position = event.aim, 
                wait_time = self.other.elements.world_duration:get() * 0.5, 
                reason = event.state
            };
        end);
        events.player_hurt(function(event)
            if entity.get_local_player() == entity.get(event.attacker, true) then
                self.screen_active = true;
                self.screen_duration = 1;
                self.screen_wait_time = self.other.elements.screen_duration:get() * 0.5;
            end;
        end);
    end, 
    draw_hit_indicator = function(self)
        if not self.screen_active or not globals.is_in_game then
            return;
        else
            self.screen_wait_time = self.screen_wait_time - globals.frametime;
            if self.screen_wait_time <= 0 then
                self.screen_duration = self.screen_duration - globals.frametime / self.screen_fade_time;
            end;
            local screen_color = self.other.elements.screen_color:get() * self.screen_duration;
            for _, line_points in ipairs(HITMARKER_LINES) do
                render.line(vector(self.center_x + line_points[1], self.center_y + line_points[2]), vector(self.center_x + line_points[3], self.center_y + line_points[4]), screen_color);
            end;
            if self.screen_duration <= 0 then
                self.screen_active = false;
            end;
            return;
        end;
    end, 
    draw_hit_markers = function(self)
        local gradient_mode, world_colors = self.other.elements.world_color:get();
        local primary_color = gradient_mode == "Double" and world_colors[1] or self.other.elements.world_color:get("Simple")[1];
        local secondary_color = gradient_mode == "Double" and world_colors[2] or primary_color;
        for marker_index = #self.hit_markers, 1, -1 do
            local hit_marker = self.hit_markers[marker_index];
            if hit_marker.fade_time <= 0 then
                table.remove(self.hit_markers, marker_index);
            else
                hit_marker.wait_time = hit_marker.wait_time - globals.frametime;
                if hit_marker.wait_time <= 0 then
                    hit_marker.fade_time = hit_marker.fade_time - globals.frametime / self.world_fade_time;
                end;
                if hit_marker.position and not hit_marker.reason then
                    local screen_position = render.world_to_screen(hit_marker.position);
                    if screen_position then
                        local alpha = hit_marker.fade_time * 255;
                        render.rect(vector(screen_position.x - 1, screen_position.y - 5), vector(screen_position.x + 1, screen_position.y + 5), color(secondary_color.r, secondary_color.g, secondary_color.b, alpha), 0, true);
                        render.rect(vector(screen_position.x - 5, screen_position.y - 1), vector(screen_position.x + 5, screen_position.y + 1), color(primary_color.r, primary_color.g, primary_color.b, alpha), 0, true);
                    end;
                end;
            end;
        end;
    end
}):struct("keep_transparency")({
    transparency = 255, 
    override = function(self, current_alpha)
        local local_player = entity.get_local_player();
        if not local_player or not local_player:is_alive() then
            return current_alpha;
        else
            local weapon = local_player:get_player_weapon();
            if not weapon then
                return current_alpha;
            else
                local weapon_class = weapon:get_classname();
                if weapon_class:find("Grenade") or weapon_class:find("Flashbang") then
                    return current_alpha;
                else
                    local fade_speed = self.other.elements.keep_model_transparency.scale:get();
                    local target_alpha = (local_player.m_bIsScoped or local_player.m_bResumeZoom) and 59 or 255;
                    if self.transparency < target_alpha then
                        self.transparency = math.min(self.transparency + fade_speed, target_alpha);
                    elseif target_alpha < self.transparency then
                        self.transparency = math.max(self.transparency - fade_speed, target_alpha);
                    end;
                    return self.transparency;
                end;
            end;
        end;
    end, 
    invoke = function(self)
        self.call_transparency_change = function(current_alpha)
            return self:override(current_alpha);
        end;
        local function on_toggle(toggle)
            events.localplayer_transparency(self.call_transparency_change, toggle:get());
        end;
        self.other.elements.keep_model_transparency:set_callback(on_toggle, true);
    end
}):struct("scope_overlay")({
    animation_speed = 16, 
    animated_size = 0, 
    animated_gap = 0, 
    overlay_ref = pui.find("Visuals", "World", "Main", "Override Zoom", "Scope Overlay"), 
    screen = render.screen_size(), 
    center = vector(0, 0), 
    lerp = function(_, current, target, amount)
        return current + (target - current) * math.min(amount, 1);
    end, 
    render = function(self)
        self.overlay_ref:override("Remove All");
        self.enabled = self.other.elements.custom_scope:get();
        self.rotated = self.other.elements.custom_scope.rotated:get();
        self.size = self.other.elements.custom_scope.size:get();
        self.gap = self.other.elements.custom_scope.gap:get();
        self.color = {
            main = self.other.elements.custom_scope.main_accent:get(), 
            edge = self.other.elements.custom_scope.edge_accent:get()
        };
        local animation_step = globals.frametime * self.animation_speed;
        self.animated_gap = self:lerp(self.animated_gap, self.gap, animation_step);
        self.animated_size = self:lerp(self.animated_size, self.size, animation_step);
        if not self.enabled then
            return self.overlay_ref:override();
        else
            local local_player = entity.get_local_player();
            if not local_player or not local_player.m_bIsScoped then
                return;
            else
                local line_width = 1;
                if self.rotated then
                    render.push_rotation(45, self.screen / 2 + 1);
                end;
                render.gradient(vector(self.center.x, self.center.y - self.animated_gap - self.animated_size), vector(self.center.x + line_width, self.center.y - self.animated_gap), self.color.edge, self.color.edge, self.color.main, self.color.main);
                render.gradient(vector(self.center.x, self.center.y + self.animated_gap + 1), vector(self.center.x + line_width, self.center.y + self.animated_gap + self.animated_size), self.color.main, self.color.main, self.color.edge, self.color.edge);
                render.gradient(vector(self.center.x - self.animated_gap - self.animated_size, self.center.y), vector(self.center.x - self.animated_gap, self.center.y + line_width), self.color.edge, self.color.main, self.color.edge, self.color.main);
                render.gradient(vector(self.center.x + self.animated_gap + 1, self.center.y), vector(self.center.x + self.animated_gap + self.animated_size, self.center.y + line_width), self.color.main, self.color.edge, self.color.main, self.color.edge);
                if self.rotated then
                    render.pop_rotation();
                end;
                return;
            end;
        end;
    end, 
    init = function(self)
        self.center = vector(math.floor(self.screen.x / 2 + 0.5), math.floor(self.screen.y / 2 + 0.5));
        local function render_scope_overlay()
            self:render();
        end;
        local function reset_scope_overlay()
            self.overlay_ref:override();
        end;
        local function on_toggle(toggle)
            self.overlay_ref:override(toggle:get() and "Remove All" or "Remove Overlay");
            events.render(render_scope_overlay, toggle:get());
            events.shutdown(reset_scope_overlay, toggle:get());
        end;
        self.other.elements.custom_scope:set_callback(on_toggle, true);
    end
}):struct("damage_indicator")({
    ref_dmg_override = pui.find("Aimbot", "Ragebot", "Selection", "Min. Damage"), 
    screen = render.screen_size(), 
    render = function(self)
        local local_player = entity.get_local_player();
        if not local_player or not local_player:is_alive() then
            return;
        else
            for _, bind in pairs(pui.get_binds()) do
                if bind.name == "Min. Damage" and bind.active then
                    render.text(1, vector(self.screen.x / 2 + 4, self.screen.y / 2 - 15), color(), "", bind.value);
                    break;
                end;
            end;
            return;
        end;
    end, 
    init = function(self)
        local function render_indicator()
            self:render();
        end;
        local function on_toggle(toggle)
            events.render(render_indicator, toggle:get());
        end;
        self.other.elements.damage_indicator:set_callback(on_toggle, true);
    end
}):struct("clientside_nickname")({
    native_BaseLocalClient_base = ffi.cast("uintptr_t**", utils.opcode_scan("engine.dll", "A1 ? ? ? ? 0F 28 C1 F3 0F 5C 80 ? ? ? ? F3 0F 11 45 ? A1 ? ? ? ? 56 85 C0 75 04 33 F6 EB 26 80 78 14 00 74 F6 8B 4D 08 33 D2 E8 ? ? ? ? 8B F0 85 F6", 1)), 
    player_info_t = ffi.typeof("            struct {\n                int64_t         unknown;\n                int64_t         steamID64;\n                char            szName[128];\n                int             userId;\n                char            szSteamID[20];\n                char            pad_0x00A8[0x10];\n                unsigned long   iSteamID;\n                char            szFriendsName[128];\n                bool            fakeplayer;\n                bool            ishltv;\n                unsigned int    customfiles[4];\n                unsigned char   filesdownloaded;\n            }\n        "), 
    run = function(self)
        self.native_GetStringUserData = utils.get_vfunc(11, ffi.typeof("$*(__thiscall*)(void*, int, int*)", self.player_info_t));
        self.last_applied_name = nil;
        self.apply = function(nickname)
            local local_player = entity.get_local_player();
            if not local_player or not local_player:is_alive() then
                return;
            elseif self.last_applied_name == nickname then
                return;
            else
                self.native_BaseLocalClient = self.native_BaseLocalClient_base[0][0];
                if not self.native_BaseLocalClient then
                    return;
                else
                    self.native_UserInfoTable = ffi.cast("void***", self.native_BaseLocalClient + 21184)[0];
                    if not self.native_UserInfoTable then
                        return;
                    else
                        self.data = self.native_GetStringUserData(self.native_UserInfoTable, local_player:get_index() - 1, nil);
                        if not self.data then
                            return;
                        else
                            self.this_name = ffi.string(self.data[0].szName);
                            if nickname ~= self.this_name and self.previous_name == nil then
                                self.previous_name = self.this_name;
                            end;
                            ffi.copy(self.data[0].szName, nickname, #nickname + 1);
                            self.last_applied_name = nickname;
                            return;
                        end;
                    end;
                end;
            end;
        end;
        self.was_applied = false;
        self.callback = function()
            self.chosen_nick = self.other.elements.clientside_nickname.input:get():sub(1, 32);
            if #self.chosen_nick == 0 then
                if self.was_applied then
                    self.was_applied = false;
                    self.last_applied_name = nil;
                    self.apply(self.previous_name or panorama.MyPersonaAPI.GetName());
                    self.previous_name = nil;
                end;
                return;
            else
                self.was_applied = true;
                self.apply(self.chosen_nick);
                return;
            end;
        end;
        local function reset_nickname()
            self.last_applied_name = nil;
            self.apply(panorama.MyPersonaAPI.GetName());
        end;
        self.other.elements.clientside_nickname:set_callback(function(toggle)
            if toggle:get() then
                events.net_update_start:set(self.callback);
                events.net_update_end:set(self.callback);
                events.shutdown:set(reset_nickname);
            else
                events.net_update_start:unset(self.callback);
                events.net_update_end:unset(self.callback);
                events.shutdown:unset(reset_nickname);
                self.apply(panorama.MyPersonaAPI.GetName());
            end;
        end);
    end
}):struct("cvars")({
    maxunlag = cvar.sv_maxunlag, 
    teammates_enemies = cvar.mp_teammates_are_enemies, 
    foot_shadows = cvar.cl_foot_contact_shadows, 
    use_buy = cvar.cl_use_opens_buy_menu, 
    legacy_desync = cvar.sv_legacy_desync, 
    clear = cvar.clear, 
    skybox_ref = pui.find("Visuals", "World", "Ambient", "Skybox Changer"), 
    skybox_name = cvar.sv_skyname, 
    ragdoll_physics = cvar.cl_ragdoll_physics_enable, 
    dt_ref = pui.find("Aimbot", "Ragebot", "Main", "Double Tap"), 
    autopeek_ref = pui.find("Aimbot", "Ragebot", "Main", "Peek Assist"), 
    force_teammate_aimbot = function(self)
        local function reset_teammate_aimbot()
            self.teammates_enemies:int(0);
        end;
        local function on_toggle(toggle)
            self.teammates_enemies:int(toggle:get() and 1 or 0);
            events.shutdown(reset_teammate_aimbot, toggle:get());
        end;
        self.other.elements.force_teamaimbot:set_callback(on_toggle, true);
    end, 
    unlock_fake_latency = function(self)
        local function reset_fake_latency()
            self.maxunlag:float(0.2);
        end;
        local function on_toggle(toggle)
            self.maxunlag:float(toggle:get() and 0.4 or 0.2);
            events.shutdown(reset_fake_latency, toggle:get());
        end;
        self.other.elements.unlock_fakelatency:set_callback(on_toggle, true);
    end, 
    no_sleeves = function(_, model_context)
        if entity.get_local_player() ~= nil then
            return not model_context.name:match("sleeve");
        else
            return true;
        end;
    end, 
    addons = function(self)
        local function reset_addons()
            self.maxunlag:float(0.2);
            self.teammates_enemies:int(0);
            self.legacy_desync:int(0);
            self.foot_shadows:int(1);
            self.use_buy:int(1);
            self.ragdoll_physics:int(1);
        end;
        self.no_sleeves_callback = function(model_context)
            return self:no_sleeves(model_context);
        end;
        self.clear_on_round_start = function()
            self.clear:call();
        end;
        self.level_init = function()
            return self:on_level_init();
        end;
        local function on_toggle(selected_addons)
            events.shutdown:set(reset_addons);
            self.foot_shadows:int(selected_addons:get(1) and 0 or 1);
            self.use_buy:int(selected_addons:get(2) and 0 or 1);
            if selected_addons:get(3) then
                events.draw_model:set(self.no_sleeves_callback);
            else
                events.draw_model:unset(self.no_sleeves_callback);
            end;
            if selected_addons:get(4) then
                events.round_start:set(self.clear_on_round_start);
            else
                events.round_start:unset(self.clear_on_round_start);
            end;
            self.skybox_ref:disabled(selected_addons:get(5));
            self.skybox_ref:override(selected_addons:get(5) and "Off" or nil);
            events.level_init(self.level_init, selected_addons:get(5) and true or false);
            self.ragdoll_physics:int(selected_addons:get(6) and 0 or 1);
        end;
        self.other.elements.addons:set_callback(on_toggle, true);
    end, 
    on_level_init = function(self)
        local skybox_name = ({
            Cobblestone = "sky_cs15_daylight03_hdr", 
            Clear = "nukeblank", 
            Gray = "sky_day02_05_hdr", 
            Monastery = "embassy", 
            Aztec = "jungle", 
            Italy = "italy", 
            Vertigo = "office", 
            Assault = "sky_cs15_daylight04_hdr", 
            Canals = "sky_venice", 
            Tibet = "cs_tibet", 
            Baggage = "cs_baggage_skybox_", 
            ["Daylight (2)"] = "vertigoblue_hdr", 
            Daylight = "sky_cs15_daylight01_hdr", 
            ["Clouds (Dark)"] = "sky_csgo_cloudy01", 
            ["Clouds (2)"] = "vertigo", 
            Clouds = "sky_cs15_daylight02_hdr", 
            ["Night (Flat)"] = "sky_csgo_night_flat", 
            ["Night (2)"] = "sky_csgo_night02b", 
            Night = "sky_csgo_night02", 
            Dusty = "sky_dust", 
            Rainy = "vietnam"
        })[self.other.elements.skybox:get()];
        self.skybox_name:string(skybox_name);
    end, 
    skybox = function(self)
        local function on_skybox_change(skybox_control)
            local skybox_name = ({
                Cobblestone = "sky_cs15_daylight03_hdr", 
                Clear = "nukeblank", 
                Gray = "sky_day02_05_hdr", 
                Monastery = "embassy", 
                Aztec = "jungle", 
                Italy = "italy", 
                Vertigo = "office", 
                Assault = "sky_cs15_daylight04_hdr", 
                Canals = "sky_venice", 
                Tibet = "cs_tibet", 
                Baggage = "cs_baggage_skybox_", 
                ["Daylight (2)"] = "vertigoblue_hdr", 
                Daylight = "sky_cs15_daylight01_hdr", 
                ["Clouds (Dark)"] = "sky_csgo_cloudy01", 
                ["Clouds (2)"] = "vertigo", 
                Clouds = "sky_cs15_daylight02_hdr", 
                ["Night (Flat)"] = "sky_csgo_night_flat", 
                ["Night (2)"] = "sky_csgo_night02b", 
                Night = "sky_csgo_night02", 
                Dusty = "sky_dust", 
                Rainy = "vietnam"
            })[skybox_control:get()];
            self.skybox_name:string(skybox_name);
        end;
        self.other.elements.skybox:set_callback(on_skybox_change, true);
    end, 
    run_callbacks = function(self)
        self:force_teammate_aimbot();
        self:unlock_fake_latency();
        self:addons();
        self:skybox();
    end
}):struct("viewmodel")({
    current_z = 68, 
    current_y = 68, 
    current_x = 68, 
    current_fov = 68, 
    target_z = 0, 
    target_y = 0, 
    target_x = 0, 
    target_fov = 68, 
    lerp_speed = 0.05, 
    cvar_fov = cvar.viewmodel_fov, 
    cvar_axis_x = cvar.viewmodel_offset_x, 
    cvar_axis_y = cvar.viewmodel_offset_y, 
    cvar_axis_z = cvar.viewmodel_offset_z, 
    raw_hand = cvar.cl_righthand:int(), 
    lerp = function(_, current_value, target_value, lerp_amount)
        return current_value + (target_value - current_value) * lerp_amount;
    end, 
    update = function(self)
        local local_player = entity.get_local_player();
        if not local_player or not local_player:is_alive() then
            return;
        else
            self.target_fov = self.other.elements.viewmodel.fov:get();
            self.target_x = self.other.elements.viewmodel.axis_x:get() / 10;
            self.target_y = self.other.elements.viewmodel.axis_y:get() / 10;
            self.target_z = self.other.elements.viewmodel.axis_z:get() / 10;
            return;
        end;
    end, 
    apply_value = function(self)
        local local_player = entity.get_local_player();
        if not local_player or not local_player:is_alive() then
            return;
        else
            self.current_fov = self:lerp(self.current_fov, self.target_fov, self.lerp_speed);
            self.current_x = self:lerp(self.current_x, self.target_x, self.lerp_speed);
            self.current_y = self:lerp(self.current_y, self.target_y, self.lerp_speed);
            self.current_z = self:lerp(self.current_z, self.target_z, self.lerp_speed);
            self.cvar_fov:float(self.current_fov, true);
            self.cvar_axis_x:float(self.current_x, true);
            self.cvar_axis_y:float(self.current_y, true);
            self.cvar_axis_z:float(self.current_z, true);
            return;
        end;
    end, 
    apply_hand = function(self)
        local local_player = entity.get_local_player();
        if not local_player or not local_player:get_player_weapon() then
            return;
        else
            local main_hand = self.other.elements.viewmodel.main_hand:get();
            local is_knife = local_player:get_player_weapon():get_classname() == "CKnife";
            local cl_righthand = cvar.cl_righthand;
            local cl_righthand_ref = cl_righthand;
            cl_righthand = cl_righthand.int;
            local right_hand_value;
            if is_knife then
                right_hand_value = main_hand == "Right" and self.other.elements.viewmodel.left_hand:get() and 0 or main_hand == "Left" and self.other.elements.viewmodel.right_hand:get() and 1 or main_hand == "Right" and 1 or 0;
            else
                right_hand_value = main_hand == "Right" and 1 or 0;
            end;
            cl_righthand(cl_righthand_ref, right_hand_value);
            return;
        end;
    end, 
    init = function(self)
        local function on_pre_render()
            self:update();
            self:apply_value();
            self:apply_hand();
        end;
        events.pre_render(on_pre_render);
    end
}):struct("aspectratio")({
    current_value = 100, 
    cvar_aspectratio = cvar.r_aspectratio, 
    apply_value = function(self, value)
        self.current_value = value;
        self.cvar_aspectratio:float(value / 100);
    end, 
    init = function(self)
        local function on_value_change(slider)
            self:apply_value(slider:get());
        end;
        self.other.elements.aspectratio.scale:set_callback(on_value_change, true);
        local function on_cvar_change(cvar_ref)
            if self.other.elements.aspectratio.scale:get() / 100 ~= cvar_ref:float() then
                self:apply_value(self.other.elements.aspectratio.scale:get());
            end;
        end;
        self.cvar_aspectratio:set_callback(on_cvar_change);
        local function reset_aspectratio()
            self.cvar_aspectratio:unset_callback(on_cvar_change);
            self.cvar_aspectratio:float(0);
        end;
        events.shutdown(reset_aspectratio);
    end
}):struct("antiaim_data")({
    packets = 0, 
    last_flick_at_lim = 0, 
    flicker_lim = false, 
    packets_lim = 0, 
    last_flick_at = 0, 
    flicker = false, 
    freestanding_ref = pui.find("Aimbot", "Anti Aim", "Angles", "Freestanding"), 
    freestanding_fs_ref = pui.find("Aimbot", "Anti Aim", "Angles", "Freestanding", "Body Freestanding"), 
    update = function(self)
        local local_player = entity.get_local_player();
        if not local_player or not local_player:is_alive() then
            return;
        else
            local antiaim_refs = self.references.antiaim;
            local angle_refs = antiaim_refs.angles;
            local yaw_refs = angle_refs.extract_yaw;
            antiaim_refs.enabled:override(true);
            yaw_refs.roll:override(false);
            yaw_refs.yaw:override("Backward");
            angle_refs.pitch:override("Down");
            yaw_refs.base:override("At Target");
            yaw_refs.snap:override(false);
            local state_index, team_index = self.localplayer:state(cmd);
            local disabler_state = self.localplayer:disabler_state(cmd);
            local state_config = self.antiaim.data[state_index] and self.antiaim.data[state_index][team_index];
            local yaw_offset = nil;
            local delay_index = math.random(1, state_config.yaw_options_ex.delay_sliders:get());
            if state_config.yaw_options_ex.delay:get() then
                self.delay_method = state_config["delay_" .. delay_index]:get();
            else
                self.delay_method = 1;
            end;
            if globals.choked_commands == 0 then
                self.packets = self.packets + 1;
                if self.packets - self.last_flick_at >= self.delay_method then
                    self.flicker = not self.flicker;
                    self.last_flick_at = self.packets;
                end;
            end;
            if state_config.yaw_mode:get() == 2 then
                if state_config.yaw_options_ex.delay:get() then
                    rage.antiaim:inverter(self.flicker);
                    yaw_offset = self.flicker and state_config.yaw_options_ex.offset_left:get() or state_config.yaw_options_ex.offset_right:get();
                else
                    rage.antiaim:inverter(self.flicker);
                    yaw_offset = self.flicker and state_config.yaw_options_ex.offset_left:get() or state_config.yaw_options_ex.offset_right:get();
                end;
            else
                yaw_offset = state_config.yaw_offset:get();
            end;
            local modifier_options = state_config.modifier_options;
            local modifier_is_random = modifier_options.randomize:get();
            self.references.antiaim.angles.extract_modifier.mode:override(state_config.modifier:get());
            local modifier_offset = state_config.modifier_offset:get();
            if modifier_is_random then
                local modifier_slider_count = modifier_options.sliders:get();
                modifier_offset = state_config["modifier_" .. math.random(modifier_slider_count)]:get();
            end;
            self.references.antiaim.angles.extract_modifier.offset:override(modifier_offset);
            local body_enabled = state_config.body:get();
            local body_options = state_config.body_options;
            local desync_refs = self.references.antiaim.angles.extract_desync;
            local limit_type = body_options.limit_type:get();
            desync_refs.inverter:override(body_enabled and body_options.inverter:get() or false);
            desync_refs.tweaks:override(body_enabled and body_options.jitter:get() and "Jitter" or "");
            local desync_enabled = false;
            local freestanding_mode = "Off";
            if body_enabled then
                local body_type = body_options.type:get();
                local tick_value = body_options.type_ticks_value:get();
                local random_value = body_options.type_random_value:get();
                desync_enabled = body_type == "Static" and state_config.body:get() or body_type == "Ticks" and not (globals.tickcount % tick_value <= 1) or utils.random_int(0, random_value) == random_value;
                freestanding_mode = ({
                    Disabled = "Off", 
                    Default = "Peek Fake", 
                    Reversed = "Peek Real"
                })[body_options.freestanding:get()];
                local random_limit_min = body_options.limit_min:get();
                local random_limit_max = body_options.limit_max:get();
                local left_limit = body_options.left_limit:get();
                local right_limit = body_options.right_limit:get();
                if limit_type == "Ticks" and globals.choked_commands == 0 then
                    self.packets_lim = self.packets_lim + 1;
                    self.delay_method_lim = body_options.limit_timing:get();
                    if self.packets_lim - self.last_flick_at_lim >= self.delay_method_lim then
                        self.flicker_lim = not self.flicker_lim;
                        self.last_flick_at_lim = self.packets_lim;
                    end;
                end;
                desync_refs.left_limit:override(limit_type == "Static" and left_limit or limit_type == "Random" and math.random(random_limit_min, random_limit_max) or self.flicker_lim and body_options.limit_tick_l:get() or body_options.limit_tick_r:get());
                desync_refs.right_limit:override(limit_type == "Static" and right_limit or limit_type == "Random" and math.random(random_limit_min, random_limit_max) or self.flicker_lim and body_options.limit_tick_l:get() or body_options.limit_tick_r:get());
            end;
            desync_refs.switch:override(desync_enabled);
            desync_refs.freestanding:override(freestanding_mode);
            local freestanding_enabled = self.antiaim.elements.freestanding:get();
            local is_disabled_for_state = self.antiaim.elements.disablers:get(disabler_state);
            if freestanding_enabled and not is_disabled_for_state then
                self.freestanding_fs_ref:set(self.antiaim.elements.body_fs:get());
                self.freestanding_ref:set(true);
            else
                self.freestanding_ref:set(false);
            end;
            local manual_direction = self.antiaim.elements.manual_yaw:get();
            if manual_direction ~= "Off" then
                local manual_offsets = {
                    Right = 90, 
                    Left = -90, 
                    Forward = 180
                };
                if manual_offsets[manual_direction] then
                    yaw_offset = manual_offsets[manual_direction];
                    yaw_refs.base:override("Local View");
                    self.freestanding_ref:override(false);
                end;
            end;
            self.references.antiaim.angles.extract_yaw.offset:override(yaw_offset);
            return;
        end;
    end, 
    init = function(self)
        local function on_createmove()
            self:update(cmd);
        end;
        events.createmove(on_createmove);
    end
}):struct("fake_lag")({
    fake_lag_ticks = 16, 
    choked_ticks = -1, 
    fake_lag_ref = pui.find("Aimbot", "Anti Aim", "Fake Lag", "Enabled"), 
    hs_ref = pui.find("Aimbot", "Ragebot", "Main", "Hide Shots"), 
    dt_ref = pui.find("Aimbot", "Ragebot", "Main", "Double Tap"), 
    fd_ref = pui.find("Aimbot", "Anti Aim", "Misc", "Fake Duck"), 
    run = function(self, cmd)
        local local_player = entity.get_local_player();
        if not local_player or not local_player:is_alive() then
            return;
        else
            local weapon = local_player:get_player_weapon();
            if not weapon or weapon == nil then
                return;
            else
                local is_deagle = weapon:get_classname() == "CDEagle";
                local is_freezetime = entity.get_game_rules().m_bFreezePeriod == true;
                if local_player.m_iShotsFired > 0 or self.dt_ref:get() or self.hs_ref:get() or self.fd_ref:get() or is_freezetime then
                    self.fake_lag_ref:override();
                    return;
                else
                    if self.antiaim.elements.options_table.fake_lag_type:get() == "Always on" then
                        if self.choked_ticks < self.fake_lag_ticks then
                            cmd.send_packet = false;
                        else
                            cmd.send_packet = true;
                            self.choked_ticks = -1;
                        end;
                        self.choked_ticks = self.choked_ticks + 1;
                        self.fake_lag_ref:override(false);
                    elseif is_deagle then
                        if self.choked_ticks < self.fake_lag_ticks then
                            cmd.send_packet = false;
                        else
                            cmd.send_packet = true;
                            self.choked_ticks = -1;
                        end;
                        self.choked_ticks = self.choked_ticks + 1;
                        self.fake_lag_ref:override(false);
                    else
                        self.fake_lag_ref:override(true);
                    end;
                    return;
                end;
            end;
        end;
    end, 
    init = function(self)
        local function on_createmove(cmd)
            self:run(cmd);
        end;
        local function on_toggle(toggle)
            events.createmove(on_createmove, toggle:get());
            local fake_lag_ref = self.fake_lag_ref;
            local fake_lag_ref_obj = fake_lag_ref;
            fake_lag_ref = fake_lag_ref.override;
            if toggle:get() then

            end;
            fake_lag_ref(fake_lag_ref_obj, nil);
        end;
        self.antiaim.elements.options_table.fake_lag:set_callback(on_toggle, true);
    end
}):struct("watermark")({
    screen = render.screen_size(), 
    cached_label = nil, 
    cached_font = nil, 
    cached_render_data = nil, 
    setup = function(self)
        self.position = vector(0, 0);
        self.dragging = false;
        self.drag_offset = vector(0, 0);
        self.drag_start_time = globals.realtime;
    end, 
    build_render_cache = function(self)
        local label_text = self.home.elements.watermark_options.label:get();
        local font_mode = WATERMARK_FONT_MODES[self.home.elements.watermark_options.font:get()] or "Custom";
        local parsed_text = self:parse_watermark_text(label_text);
        local prefix_text = parsed_text.prefix;
        local main_text = parsed_text.text;
        local postfix_text = parsed_text.postfix;
        if font_mode == 2 then
            main_text = main_text:upper();
            if prefix_text ~= "" then
                prefix_text = prefix_text:upper();
            end;
            if postfix_text ~= "" then
                postfix_text = postfix_text:upper();
            end;
        end;
        local full_preview_text = (parsed_text.prefix_icon ~= "" and parsed_text.prefix_icon .. " " or "") .. prefix_text .. main_text .. postfix_text .. (parsed_text.postfix_icon ~= "" and " " .. parsed_text.postfix_icon or "");
        local utf8_chars = self:split_utf8(main_text);
        self.cached_label = label_text;
        self.cached_font = font_mode;
        self.cached_render_data = {
            font_mode = font_mode,
            align_mode = "c",
            prefix_text = prefix_text,
            main_text = main_text,
            postfix_text = postfix_text,
            prefix_icon = parsed_text.prefix_icon,
            postfix_icon = parsed_text.postfix_icon,
            preview_text = full_preview_text,
            text_size = render.measure_text(font_mode, "c", full_preview_text),
            utf8_chars = utf8_chars,
            char_count = #utf8_chars
        };
    end, 
    get_render_cache = function(self)
        local label_text = self.home.elements.watermark_options.label:get();
        local font_mode = WATERMARK_FONT_MODES[self.home.elements.watermark_options.font:get()] or "Custom";
        if self.cached_render_data == nil or self.cached_label ~= label_text or self.cached_font ~= font_mode then
            self:build_render_cache();
        end;
        return self.cached_render_data;
    end, 
    calculate_pulse = function(_, phase_offset, speed)
        return math.abs(math.sin(globals.realtime * speed % math.pi + phase_offset));
    end, 
    on_mouse_input = function(self)
        return not self.dragging;
    end, 
    update_watermark_position = function(self, cursor_position, text_size, screen_size)
        local screen_center_x = self.screen.x / 2;
        local screen_center_y = self.screen.y / 2;
        local snap_distance = 10;
        local new_position = vector(cursor_position.x - self.drag_offset.x, cursor_position.y - self.drag_offset.y);
        if math.abs(new_position.x - screen_center_x) < snap_distance then
            new_position.x = screen_center_x;
        end;
        if math.abs(new_position.y - screen_center_y) < snap_distance then
            new_position.y = screen_center_y;
        end;
        new_position.x = math.max(text_size.x / 2, math.min(screen_size.x - text_size.x / 2, new_position.x));
        new_position.y = math.max(text_size.y / 2, math.min(screen_size.y - text_size.y / 2, new_position.y));
        self.home.elements.watermark_options.pos_x:set(new_position.x);
        self.home.elements.watermark_options.pos_y:set(new_position.y);
        self.position = new_position;
    end, 
    parse_watermark_text = function(_, raw_text)
        local parsed_text = {
            text = "", 
            postfix_icon = "", 
            prefix_icon = "", 
            postfix = "", 
            prefix = ""
        };
        local prefix_icon_start, prefix_icon_end = raw_text:find("icon_pre=");
        if prefix_icon_start then
            local next_prefix_icon_tag = math.min(raw_text:find("pre=", prefix_icon_end + 1) or math.huge, raw_text:find("m=", prefix_icon_end + 1) or math.huge, raw_text:find("post=", prefix_icon_end + 1) or math.huge, raw_text:find("icon_post=", prefix_icon_end + 1) or math.huge);
            if next_prefix_icon_tag ~= math.huge then
                parsed_text.prefix_icon = pui.get_icon(raw_text:sub(prefix_icon_end + 1, next_prefix_icon_tag - 1):gsub("%s+$", ""));
            else
                parsed_text.prefix_icon = pui.get_icon(raw_text:sub(prefix_icon_end + 1));
            end;
        end;
        local postfix_icon_start, postfix_icon_end = raw_text:find("icon_post=");
        if postfix_icon_start then
            local next_postfix_icon_tag = math.min(raw_text:find("pre=", postfix_icon_end + 1) or math.huge, raw_text:find("m=", postfix_icon_end + 1) or math.huge, raw_text:find("post=", postfix_icon_end + 1) or math.huge, raw_text:find("icon_pre=", postfix_icon_end + 1) or math.huge);
            if next_postfix_icon_tag ~= math.huge then
                parsed_text.postfix_icon = pui.get_icon(raw_text:sub(postfix_icon_end + 1, next_postfix_icon_tag - 1):gsub("%s+$", ""));
            else
                parsed_text.postfix_icon = pui.get_icon(raw_text:sub(postfix_icon_end + 1));
            end;
        end;
        local prefix_start, prefix_end = raw_text:find("pre=");
        if prefix_start then
            local next_prefix_tag = math.min(raw_text:find("m=", prefix_end + 1) or math.huge, raw_text:find("post=", prefix_end + 1) or math.huge, raw_text:find("icon_pre=", prefix_end + 1) or math.huge, raw_text:find("icon_post=", prefix_end + 1) or math.huge);
            if next_prefix_tag ~= math.huge then
                parsed_text.prefix = raw_text:sub(prefix_end + 1, next_prefix_tag - 1):gsub("%s+$", "");
            else
                parsed_text.prefix = raw_text:sub(prefix_end + 1);
            end;
        end;
        local main_text_start, main_text_end = raw_text:find("m=");
        if main_text_start then
            local next_main_text_tag = math.min(raw_text:find("pre=", main_text_end + 1) or math.huge, raw_text:find("post=", main_text_end + 1) or math.huge, raw_text:find("icon_pre=", main_text_end + 1) or math.huge, raw_text:find("icon_post=", main_text_end + 1) or math.huge);
            if next_main_text_tag ~= math.huge then
                parsed_text.text = raw_text:sub(main_text_end + 1, next_main_text_tag - 1):gsub("%s+$", "");
            else
                parsed_text.text = raw_text:sub(main_text_end + 1);
            end;
        end;
        local postfix_start, postfix_end = raw_text:find("post=");
        if postfix_start then
            local next_postfix_tag = math.min(raw_text:find("pre=", postfix_end + 1) or math.huge, raw_text:find("m=", postfix_end + 1) or math.huge, raw_text:find("icon_pre=", postfix_end + 1) or math.huge, raw_text:find("icon_post=", postfix_end + 1) or math.huge);
            if next_postfix_tag ~= math.huge then
                parsed_text.postfix = raw_text:sub(postfix_end + 1, next_postfix_tag - 1):gsub("%s+$", "");
            else
                parsed_text.postfix = raw_text:sub(postfix_end + 1);
            end;
        end;
        if not prefix_start and not postfix_start and not main_text_start and not prefix_icon_start and not postfix_icon_start then
            parsed_text.text = raw_text;
        end;
        return parsed_text;
    end, 
    split_utf8 = function(_, text)
        local characters = {};
        local byte_index = 1;
        while byte_index <= #text do
            local current_byte = string.byte(text, byte_index);
            local byte_length = 1;
            if current_byte >= 240 then
                byte_length = 4;
            elseif current_byte >= 224 then
                byte_length = 3;
            elseif current_byte >= 192 then
                byte_length = 2;
            end;
            table.insert(characters, text:sub(byte_index, byte_index + byte_length - 1));
            byte_index = byte_index + byte_length;
        end;
        return characters;
    end, 
    render_gradient_text_with_parts = function(self, font_mode, position, prefix_text, postfix_text, prefix_icon, postfix_icon, utf8_chars, char_count, gradient_speed, rainbow_mode, gradient_hue, gradient_saturation, prefix_color, postfix_color, align_mode)
        local text_parts = {};
        local prefix_hex = prefix_color:to_hex();
        local postfix_hex = postfix_color:to_hex();
        if prefix_icon ~= "" then
            text_parts[#text_parts + 1] = "\a" .. prefix_hex .. prefix_icon .. " ";
        end;
        if prefix_text ~= "" then
            text_parts[#text_parts + 1] = "\a" .. prefix_hex .. prefix_text;
        end;
        for char_index = 1, char_count do
            local character = utf8_chars[char_index];
            local pulse = self:calculate_pulse((char_index - 1) / char_count * 2, gradient_speed);
            local min_brightness = 0.5;
            local hue = rainbow_mode == 1 and (char_index - 1) / char_count or gradient_hue / 10;
            local saturation = gradient_saturation / 10;
            local gradient_hex = color():as_hsv(hue, saturation, WATERMARK_VALUE * (min_brightness + (1 - min_brightness) * (1 - pulse))):to_hex();
            text_parts[#text_parts + 1] = "\a" .. gradient_hex .. character;
        end;
        if postfix_text ~= "" then
            text_parts[#text_parts + 1] = "\a" .. postfix_hex .. postfix_text;
        end;
        if postfix_icon ~= "" then
            text_parts[#text_parts + 1] = " \a" .. postfix_hex .. postfix_icon;
        end;
        local formatted_text = table.concat(text_parts);
        render.text(font_mode, position, color(), align_mode, formatted_text);
    end, 
    render_colored_text = function(_, font_mode, position, prefix_text, main_text, postfix_text, prefix_icon, postfix_icon, prefix_color, main_color, postfix_color, align_mode)
        local text_parts = {};
        local prefix_hex = prefix_color:to_hex();
        local main_hex = main_color:to_hex();
        local postfix_hex = postfix_color:to_hex();
        if prefix_icon ~= "" then
            text_parts[#text_parts + 1] = "\a" .. prefix_hex .. prefix_icon .. " ";
        end;
        if prefix_text ~= "" then
            text_parts[#text_parts + 1] = "\a" .. prefix_hex .. prefix_text;
        end;
        text_parts[#text_parts + 1] = "\a" .. main_hex .. main_text;
        if postfix_text ~= "" then
            text_parts[#text_parts + 1] = "\a" .. postfix_hex .. postfix_text;
        end;
        if postfix_icon ~= "" then
            text_parts[#text_parts + 1] = " \a" .. postfix_hex .. postfix_icon;
        end;
        local formatted_text = table.concat(text_parts);
        render.text(font_mode, position, main_color, align_mode, formatted_text);
    end, 
    is_point_in_rect = function(_, point, rect)
        return point.x >= rect.x1 and point.x <= rect.x2 and point.y >= rect.y1 and point.y <= rect.y2;
    end, 
    render_center_lines = function(_, screen_size, position, text_size)
        local center_x = screen_size.x / 2;
        local center_y = screen_size.y / 2;
        local distance_x = math.abs(position.x - center_x);
        local distance_y = math.abs(position.y - center_y);
        local fade_distance = 100;
        local alpha_x = math.max(0, 255 - distance_x / fade_distance * 255);
        local alpha_y = math.max(0, 255 - distance_y / fade_distance * 255);
        local vertical_line_color = color(255, 255, 255, alpha_x);
        local horizontal_line_color = color(255, 255, 255, alpha_y);
        if distance_y < fade_distance then
            render.line(vector(position.x - text_size.x / 2, center_y), vector(position.x + text_size.x / 2, center_y), horizontal_line_color);
        end;
        if distance_x < fade_distance then
            render.line(vector(center_x, position.y - text_size.y / 2), vector(center_x, position.y + text_size.y / 2), vertical_line_color);
        end;
    end, 
    render = function(self)
        if not globals.is_in_game then
            return;
        else
            local render_cache = self:get_render_cache();
            local prefix_text = render_cache.prefix_text;
            local main_text = render_cache.main_text;
            local postfix_text = render_cache.postfix_text;
            local prefix_icon = render_cache.prefix_icon;
            local postfix_icon = render_cache.postfix_icon;
            local utf8_chars = render_cache.utf8_chars;
            local char_count = render_cache.char_count;
            local font_mode = render_cache.font_mode;
            local align_mode = render_cache.align_mode;
            local main_color = self.home.elements.watermark_options.main_accent:get();
            local prefix_color = self.home.elements.watermark_options.prefix_accent:get();
            local postfix_color = self.home.elements.watermark_options.postfix_accent:get();
            self.position = vector(self.home.elements.watermark_options.pos_x:get(), self.home.elements.watermark_options.pos_y:get());
            local cursor_position = pui.get_mouse_position();
            local text_size = render_cache.text_size;
            local is_hovered = self:is_point_in_rect(cursor_position, {
                x1 = self.position.x - text_size.x / 2, 
                y1 = self.position.y - text_size.y / 2, 
                x2 = self.position.x + text_size.x / 2, 
                y2 = self.position.y + text_size.y / 2
            });
            local is_menu_visible = pui.get_alpha() > 0;
            if common.is_button_down(1) then
                if is_hovered and not self.dragging and is_menu_visible then
                    self.dragging = true;
                    self.drag_offset = vector(cursor_position.x - self.position.x, cursor_position.y - self.position.y);
                end;
            elseif self.dragging and common.is_button_released(1) then
                self.dragging = false;
            end;
            if self.dragging and is_menu_visible then
                self:render_center_lines(self.screen, self.position, text_size);
                self:update_watermark_position(cursor_position, text_size, self.screen);
            end;
            if self.home.elements.watermark_options.gradient_switch:get() then
                self:render_gradient_text_with_parts(font_mode, self.position, prefix_text, postfix_text, prefix_icon, postfix_icon, utf8_chars, char_count, self.home.elements.watermark_options.gradient_speed:get(), self.home.elements.watermark_options.gradient_rainbow:get() == true and 1 or 0, self.home.elements.watermark_options.gradient_hue:get(), self.home.elements.watermark_options.gradient_saturation:get(), prefix_color, postfix_color, align_mode);
            else
                self:render_colored_text(font_mode, self.position, prefix_text, main_text, postfix_text, prefix_icon, postfix_icon, prefix_color, main_color, postfix_color, align_mode);
            end;
            return;
        end;
    end, 
    init = function(self)
        self:setup();
        local function render_watermark()
            self:render();
        end;
        local function on_label_change(label_control)
            self.cached_render_data = nil;
            if label_control:get() ~= "" then
                events.render:set(render_watermark);
            else
                events.render:unset(render_watermark);
            end;
        end;
        local function on_font_change(_)
            self.cached_render_data = nil;
        end;
        self.home.elements.watermark_options.label:set_callback(on_label_change, true);
        self.home.elements.watermark_options.font:set_callback(on_font_change, true);
    end
}):struct("sidebar")({
    setup = function(self)
        self.script_name = "Nyanza Snapshot";
        self.script_icon = "paw";
        self.script_icon_glyph = pui.get_icon(self.script_icon);
        self.text_length = #self.script_name;
        self.start_time = globals.realtime;
        self.icon_fade_duration = 1;
        self.wave_delay = 0.3;
        self.wave_duration = 1.5;
        self.char_spawn_duration = 0.1;
        self.gradient_fade_duration = 1.5;
        self.last_version_index = nil;
    end, 
    pulse = function(_, phase_offset, speed)
        return math.abs(math.sin(globals.realtime * (speed or 1) + (phase_offset or 0)));
    end, 
    render = function(self)
        if pui.get_alpha() == 0 then
            return;
        else
            local version_progress = math.floor((math.sin(globals.curtime) * 0.5 + 0.5) * 80) + 1;
            if self.last_version_index ~= version_progress then
                self.home.elements.progress_version_bar:set(version_progress);
                self.last_version_index = version_progress;
            end;
            local elapsed_time = globals.realtime - self.start_time;
            local base_hue, base_saturation, base_value = pui.get_style("Link Active"):to_hsv();
            local active_text_color = pui.get_style("Active Text");
            local is_icon_fading = elapsed_time < self.icon_fade_duration;
            local is_wave_waiting = self.icon_fade_duration <= elapsed_time and elapsed_time < self.icon_fade_duration + self.wave_delay;
            local is_wave_running = self.icon_fade_duration + self.wave_delay <= elapsed_time and elapsed_time < self.icon_fade_duration + self.wave_delay + self.wave_duration;
            local is_gradient_transition = self.icon_fade_duration + self.wave_delay + self.wave_duration <= elapsed_time and elapsed_time < self.icon_fade_duration + self.wave_delay + self.wave_duration + self.gradient_fade_duration;
            local is_gradient_complete = self.icon_fade_duration + self.wave_delay + self.wave_duration + self.gradient_fade_duration <= elapsed_time;
            local icon_alpha = is_icon_fading and elapsed_time / self.icon_fade_duration or 1;
            local wave_progress = is_wave_running and (elapsed_time - self.icon_fade_duration - self.wave_delay) / self.wave_duration or 0;
            local gradient_progress = is_gradient_transition and (elapsed_time - self.icon_fade_duration - self.wave_delay - self.wave_duration) / self.gradient_fade_duration or is_gradient_complete and 1 or 0;
            local sidebar_parts = {};
            for char_index = 1, self.text_length do
                local character = self.script_name:sub(char_index, char_index);
                local char_alpha = 0;
                if is_wave_running then
                    local char_start = (char_index - 1) * self.char_spawn_duration / self.wave_duration;
                    local char_finish = char_start + self.char_spawn_duration * 2 / self.wave_duration;
                    if char_start <= wave_progress and wave_progress <= char_finish then
                        char_alpha = (wave_progress - char_start) / (char_finish - char_start);
                    elseif char_finish < wave_progress then
                        char_alpha = 1;
                    end;
                elseif is_gradient_transition or is_gradient_complete then
                    char_alpha = 1;
                end;
                local blended_char_color = active_text_color;
                if (is_gradient_transition or is_gradient_complete) and char_alpha > 0 then
                    local pulse_value = 0.5 + 0.5 * self:pulse((char_index - 1) / self.text_length * 2, 2);
                    local gradient_color = color():as_hsv(base_hue, base_saturation, base_value * pulse_value);
                    local active_r, active_g, active_b = active_text_color:unpack();
                    local gradient_r, gradient_g, gradient_b = gradient_color:unpack();
                    blended_char_color = color(active_r + (gradient_r - active_r) * gradient_progress, active_g + (gradient_g - active_g) * gradient_progress, active_b + (gradient_b - active_b) * gradient_progress);
                end;
                blended_char_color = color(blended_char_color.r, blended_char_color.g, blended_char_color.b, blended_char_color.a * char_alpha);
                sidebar_parts[#sidebar_parts + 1] = "\a" .. blended_char_color:to_hex() .. character;
            end;
            local icon_color = active_text_color:clone();
            if is_icon_fading then
                icon_color = color(icon_color.r, icon_color.g, icon_color.b, icon_color.a * icon_alpha);
            elseif is_wave_waiting then
                icon_color = active_text_color;
            elseif is_wave_running or is_gradient_transition or is_gradient_complete then
                local gradient_icon_color = color():as_hsv(base_hue, base_saturation, base_value * 0.8);
                local active_r, active_g, active_b = active_text_color:unpack();
                local gradient_r, gradient_g, gradient_b = gradient_icon_color:unpack();
                icon_color = color(active_r + (gradient_r - active_r) * gradient_progress, active_g + (gradient_g - active_g) * gradient_progress, active_b + (gradient_b - active_b) * gradient_progress);
            end;
            pui.sidebar(table.concat(sidebar_parts), "\a" .. icon_color:to_hex() .. self.script_icon_glyph);
            return;
        end;
    end, 
    init = function(self)
        self:setup();
        local function render_sidebar()
            self:render();
        end;
        events.render(render_sidebar);
    end
});
app.home:init();
app.antiaim:init();
app.other:init();
app.watermark:init();
app.sidebar:init();
app.localplayer:init();
app.antiaim_data:init();
app.force_break_lc:init();
app.player_animations:update();
app.fake_lag:init();
app.tweaks:init();
app.safe_head:init();
app.avoid_backstab:invoke();
app.presets:init();
app.log_events:init();
app.fast_ladder:init();
app.no_fall_damage:init();
app.freezetime_fakeduck:init();
app.fakeduck_speed:init();
app.hitmarkers:init();
app.csco_roll:init();
app.manual_arrows:init();
app.keep_transparency:invoke();
app.scope_overlay:init();
app.damage_indicator:init();
app.cvars:run_callbacks();
app.viewmodel:init();
app.aspectratio:init();
app.clientside_nickname:run();
