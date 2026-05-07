# Caishen - a Godot Engine game

## What is this?
It's a Godot Engine 4.4.1.stable game made primarly for web browsers.
I wanted to try many 2D features of Godot and see how much a browser game can handle.

## Can I download this and play?
No. This is only code/scene repository with assets that were either made or modified by me.
Rest of the assets are mentioned in CREDITS.txt and in game.

To play this game go here: [https://wolfish-software.itch.io/caishen-vs-ai](https://wolfish-software.itch.io/caishen-vs-ai)

## What was cool?
- Making tracking eye effects, [available here](https://github.com/wolfish/godot-tracking-eye)
- Converting ASCII-art .txt files into images on-runtime
- Playing with Bones2D/Skeleton2D presets to make animations
- Creating rotating planks that react to player movement and landing impacts (I couldn't make this with Joints2D so I created something from scratch)
- Using Sprite2D with CanvasMaterial to overcome Godot Engine maximum light limit per-scene to make city lights/starry sky
- Implementing different control systems

## What should be better?
- Directory structure, I didn't expect to finish this game and it started to grew bigger before I realized
- Separate player scenes for every minigame, currently PlayerMap contains all logic for walking on main map and also for boss fight, it should be separate as I done for later minigames
- Use of AnimationTree instead of coding tweens everywhere, when it got big it become really painfull to maintain and debug
