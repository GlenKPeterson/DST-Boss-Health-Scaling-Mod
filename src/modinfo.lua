name = "Boss Health Scaling"
version = "0.0.3"
description = "Automatically scales boss health according to the number of active players (up to 6). " ..
        "A redesign of 'Automatic Health Adjust' by Serp.  Do not enable them both in the same world!\n\n" ..
        "Version: " .. version .. "\n" ..
        "https://github.com/GlenKPeterson/DST-Boss-Health-Scaling-Mod"
author = "Uncrushed"
forumthread = ""

api_version = 10

dst_compatible = true

client_only_mod = false
all_clients_require_mod = false

icon_atlas = "modicon.xml"
icon = "modicon.tex"

server_filter_tags = {
    "boss health scaling",
}

configuration_options = {
    {
        name = "boss-health-scaling",
        label = "Maximum Boss Health",
        hover = "Sets the maximum health for bosses with one player. " ..
                "Health scales linearly with additional players, reaching default DST health at 6 players.\n\n" ..
                "Note: Misery Toadstool and Enraged Klaus get 2x the selected maximum health.",
        options = {
            {description = "3K Med Treeguard", data = 3000},
            {description = "4K Deerclops", data = 4000},
            {description = "5K Eye of Terror", data = 5000},
            {description = "6K Moose/Goose", data = 6000},
            {description = "8K Frostjaw", data = 8000},
            {description = "10K Anc Guardian", data = 10000},
            {description = "22.5K Bee Queen", data = 22500},
        },
        default = 4000,
    },
}