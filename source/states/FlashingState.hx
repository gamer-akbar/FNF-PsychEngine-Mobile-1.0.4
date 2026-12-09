package states;

import flixel.FlxSubState;

import flixel.effects.FlxFlicker;
import lime.app.Application;

class FlashingState extends MusicBeatState
{
	public static var leftState:Bool = false;

	var texts:FlxTypedSpriteGroup<FlxText>;
	var yesButton:FlxText;
	var noButton:FlxText;
	var bg:FlxSprite;

	override function create()
	{
		super.create();

		bg = new FlxSprite().makeGraphic(FlxG.width, FlxG.height, FlxColor.BLACK);
		add(bg);

		texts = new FlxTypedSpriteGroup<FlxText>();
		texts.alpha = 0.0;
		add(texts);

		var warnText:FlxText = new FlxText(0, 0, FlxG.width,
			"Hey, watch out!\n\nThis Mod contains some flashing lights!\n\nDo you wish to disable them?");
		warnText.setFormat(Paths.font("vcr.ttf"), 32, FlxColor.WHITE, CENTER);
		warnText.screenCenter(Y);
		warnText.y -= 60;
		texts.add(warnText);

		// Full touchscreen: two big buttons, just tap one (no D-pad / A / B buttons)
		final buttonY:Float = (warnText.y + warnText.height) + 70;
		final buttonW:Int = 240;

		yesButton = new FlxText((FlxG.width / 2) - buttonW - 20, buttonY, buttonW, "Yes");
		yesButton.setFormat(Paths.font("vcr.ttf"), 56, FlxColor.WHITE, CENTER);
		texts.add(yesButton);

		noButton = new FlxText((FlxG.width / 2) + 20, buttonY, buttonW, "No");
		noButton.setFormat(Paths.font("vcr.ttf"), 56, FlxColor.WHITE, CENTER);
		texts.add(noButton);

		FlxTween.tween(texts, {alpha: 1.0}, 0.5);
	}

	override function update(elapsed:Float)
	{
		if (leftState)
		{
			super.update(elapsed);
			return;
		}

		if (TouchUtil.justPressed && texts.alpha > 0.5)
		{
			if (TouchUtil.overlaps(yesButton))
				choose(true);
			else if (TouchUtil.overlaps(noButton))
				choose(false);
		}
		else if (controls.BACK) // Android back gesture: skip without changing the setting
		{
			leftState = true;
			FlxTransitionableState.skipNextTransIn = true;
			FlxTransitionableState.skipNextTransOut = true;
			FlxG.sound.play(Paths.sound('cancelMenu'));
			FlxTween.tween(texts, {alpha: 0}, 1, {
				onComplete: (_) -> MusicBeatState.switchState(new TitleState())
			});
		}

		super.update(elapsed);
	}

	function choose(disableFlashing:Bool):Void
	{
		leftState = true;
		FlxTransitionableState.skipNextTransIn = true;
		FlxTransitionableState.skipNextTransOut = true;

		ClientPrefs.data.flashing = !disableFlashing;
		ClientPrefs.saveSettings();
		FlxG.sound.play(Paths.sound('confirmMenu'));

		final button:FlxText = disableFlashing ? yesButton : noButton;
		(disableFlashing ? noButton : yesButton).alpha = 0.4;
		FlxFlicker.flicker(button, 1, 0.1, false, true, function(flk:FlxFlicker)
		{
			new FlxTimer().start(0.5, function(tmr:FlxTimer)
			{
				FlxTween.tween(texts, {alpha: 0}, 0.2, {
					onComplete: (_) -> MusicBeatState.switchState(new TitleState())
				});
			});
		});
	}
}
