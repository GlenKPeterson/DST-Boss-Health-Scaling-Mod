name = "Boss Health Scaling"
version = "0.0.4"
-- Has to fit in appropriate rectangle on mod config screen.
description = "Caps solo boss health, leaving weaker mobs unchanged. " ..
        "Automatically scales linearly to default DST health at 6 players. " ..
        "Misery Toadstool and Enraged Klaus get twice the selected cap.\n" ..
        "\n" ..
        "Available caps (with representative bosses):\n" ..
        " - 3K Medium Treeguard\n" ..
        " - 4K Deerclops (mod default)\n" ..
        " - 5K Eye of Terror\n" ..
        " - 6K Moose/Goose\n" ..
        " - 8K Frostjaw\n" ..
        " - 10K Ancient Guardian\n" ..
        " - 22.5K Bee Queen\n" ..
        "\n" ..
        "A redesign of \"Automatic Health Adjust\" by Serp.\n" ..
        "Do not enable both in the same world!\n" ..
        "Version: " .. version .. "\n" ..
        "github.com/GlenKPeterson/DST-Boss-Health-Scaling-Mod"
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
        -- 148 character maximum
        hover = "Caps solo boss health. Automatically scales linearly to default DST health at 6 players. " ..
                "Misery Toadstool and Enraged Klaus get twice the selected cap.",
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