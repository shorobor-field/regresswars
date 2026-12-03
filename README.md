# regress (রিগ্রেস)

a tiny daily turf war for two, set in Dhaka. চাঁদা তোলো, এলাকা দখল করো. advance wars, shrunk to an 8x10 board and 10 days.

- same map for everyone each day, plus one rule twist
- 4 units, no dice, capture the enemy flag or rout them
- pass & play on one device, or send turns as links in your group chat

play: https://shorobor-field.github.io/regresswars/

it's a single static `index.html` with no build step and no backend. the whole game state rides in the link's `#hash`.

## credits

Look: "xerox Dhaka". The city is made of thresholded two-tone photos chopped into cells. Roads and alleys are grey tape. Shops (৳), garages (tyres), hideouts (flags) and the metro are printed flat in ink, and crews are die-cut photo stickers that flip over when spent. Sources are in `art/`.

Numerals: Li Subha Letterpress. Grenadier placeholder from the [1-Bit Pack](https://kenney.nl/assets/1-bit-pack) by Kenney, CC0.

The previous pixel look is kept on the `og-pixel` branch and playable at `/experiments/pixel/`.

## Classic

The original simple pixel version is frozen at `/classic/` (https://shorobor-field.github.io/regresswars/classic/) and on the `classic` branch. It shares the same server, so its invite links work like the main game but keep opening in the classic look.
