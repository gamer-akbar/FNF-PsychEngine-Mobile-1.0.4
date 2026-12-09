package states;

import flixel.FlxObject;
import flixel.effects.FlxFlicker;
import lime.app.Application;
import states.editors.MasterEditorMenu;
import options.OptionsState;

enum MainMenuColumn {
	LEFT;
	CENTER;
	RIGHT;
}

class MainMenuState extends MusicBeatState
{
	public static var psychEngineVersion:String = '1.0.4'; // This is also used for Discord RPC
	public static var curSelected:Int = 0;
	public static var curColumn:MainMenuColumn = CENTER;

	var menuItems:FlxTypedGroup<FlxSprite>;
	var leftItem:FlxSprite;
	var rightItem:FlxSprite;

	//Centered/Text options
	var optionShit:Array<String> = [
		'story_mode',
		'freeplay',
		#if MODS_ALLOWED 'mods', #end
		'credits'
	];

	var leftOption:String = #if ACHIEVEMENTS_ALLOWED 'achievements' #else null #end;
	var rightOption:String = 'options';

	var magenta:FlxSprite;

	static var showOutdatedWarning:Bool = true;
	override function create()
	{
		super.create();
		addBackButton();

		#if MODS_ALLOWED
		Mods.pushGlobalMods();
		#end
		Mods.loadTopMod();

		#if DISCORD_ALLOWED
		// Updating Discord Rich Presence
		DiscordClient.changePresence("In the Menus", null);
		#end

		persistentUpdate = persistentDraw = true;

		var bg:FlxSprite = new FlxSprite().loadGraphic(Paths.image('menuBG'));
		bg.antialiasing = ClientPrefs.data.antialiasing;
		bg.scrollFactor.set();
		fitToScreen(bg);
		add(bg);

		magenta = new FlxSprite().loadGraphic(Paths.image('menuDesat'));
		magenta.antialiasing = ClientPrefs.data.antialiasing;
		magenta.scrollFactor.set();
		fitToScreen(magenta);
		magenta.visible = false;
		magenta.color = 0xFFfd719b;
		add(magenta);

		menuItems = new FlxTypedGroup<FlxSprite>();
		add(menuItems);

		// Visible area of the screen in game coordinates. The scale mode zooms the game to cover the
		// whole screen, so on screens taller/narrower than 9:16 the edges get cropped. Everything is
		// laid out inside this visible area and centered on the screen.
		var screenRatio:Float = FlxG.stage.stageWidth / FlxG.stage.stageHeight;
		var visW:Float = Math.min(FlxG.width, FlxG.height * screenRatio);
		var visH:Float = Math.min(FlxG.height, FlxG.width / screenRatio);
		var visLeft:Float = (FlxG.width - visW) / 2;
		var visTop:Float = (FlxG.height - visH) / 2;

		// shrink the menu a bit if the visible area is too small for it
		var fit:Float = Math.min(1, Math.min((visW * 0.92) / 615, visH / 1050));
		var spacing:Float = 165 * fit;
		var itemH:Float = 122 * fit;
		var iconH:Float = 190 * fit;
		var gap:Float = 70 * fit; // space between the main items and the icon row

		// one centered column: main items on top, achievements + options row at the bottom
		var stackH:Float = ((optionShit.length - 1) * spacing) + itemH + gap + iconH;
		var startY:Float = visTop + (visH - stackH) / 2;
		var centerX:Float = FlxG.width / 2;

		for (num => option in optionShit)
		{
			var item:FlxSprite = createMenuItem(option, 0, startY + (num * spacing), fit, visW * 0.94);
			item.x = centerX - item.width / 2;
		}

		var iconY:Float = startY + ((optionShit.length - 1) * spacing) + itemH + gap;
		var iconGap:Float = 60 * fit;
		if (leftOption != null)
			leftItem = createMenuItem(leftOption, 0, iconY, fit);
		if (rightOption != null)
			rightItem = createMenuItem(rightOption, 0, iconY, fit);
		if (leftItem != null && rightItem != null)
		{
			leftItem.x = centerX - iconGap / 2 - leftItem.width;
			rightItem.x = centerX + iconGap / 2;
		}
		else if (leftItem != null)
			leftItem.x = centerX - leftItem.width / 2;
		else if (rightItem != null)
			rightItem.x = centerX - rightItem.width / 2;

		var psychVer:FlxText = new FlxText(0, visTop + visH - 60, FlxG.width, "Psych Engine v" + psychEngineVersion, 12);
		psychVer.scrollFactor.set();
		psychVer.setFormat(Paths.font("vcr.ttf"), 16, FlxColor.WHITE, CENTER, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
		add(psychVer);
		var fnfVer:FlxText = new FlxText(0, visTop + visH - 36, FlxG.width, "Friday Night Funkin' v" + Application.current.meta.get('version'), 12);
		fnfVer.scrollFactor.set();
		fnfVer.setFormat(Paths.font("vcr.ttf"), 16, FlxColor.WHITE, CENTER, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
		add(fnfVer);
		changeItem();

		#if ACHIEVEMENTS_ALLOWED
		// Unlocks "Freaky on a Friday Night" achievement if it's a Friday and between 18:00 PM and 23:59 PM
		var leDate = Date.now();
		if (leDate.getDay() == 5 && leDate.getHours() >= 18)
			Achievements.unlock('friday_night_play');

		#if MODS_ALLOWED
		Achievements.reloadList();
		#end
		#end

		#if CHECK_FOR_UPDATES
		if (showOutdatedWarning && ClientPrefs.data.checkForUpdates && substates.OutdatedSubState.updateVersion != psychEngineVersion) {
			persistentUpdate = false;
			showOutdatedWarning = false;
			openSubState(new substates.OutdatedSubState());
		}
		#end

	}

	function fitToScreen(spr:FlxSprite):Void
	{
		// scale to cover the whole portrait screen (like CSS background-size: cover)
		var scale:Float = Math.max(FlxG.width / spr.frameWidth, FlxG.height / spr.frameHeight);
		spr.scale.set(scale, scale);
		spr.updateHitbox();
		spr.screenCenter();
	}

	function createMenuItem(name:String, x:Float, y:Float, scale:Float = 1, maxWidth:Float = 0):FlxSprite
	{
		var menuItem:FlxSprite = new FlxSprite(x, y);
		menuItem.frames = Paths.getSparrowAtlas('mainmenu/menu_$name');
		menuItem.animation.addByPrefix('idle', '$name idle', 24, true);
		menuItem.animation.addByPrefix('selected', '$name selected', 24, true);
		menuItem.animation.play('idle');
		if (maxWidth > 0)
		{
			// the 'selected' frame can be wider than 'idle' (e.g. Story Mode), so size by the widest one
			var sel = menuItem.frames.getByName('$name selected0000');
			var selW:Float = (sel != null) ? sel.sourceSize.x : menuItem.frameWidth;
			scale = Math.min(scale, maxWidth / Math.max(selW, menuItem.frameWidth));
		}
		menuItem.scale.set(scale, scale);
		menuItem.updateHitbox();
		
		menuItem.antialiasing = ClientPrefs.data.antialiasing;
		menuItem.scrollFactor.set();
		menuItems.add(menuItem);
		return menuItem;
	}

	var selectedSomethin:Bool = false;

	override function update(elapsed:Float)
	{
		if (FlxG.sound.music.volume < 0.8)
			FlxG.sound.music.volume = Math.min(FlxG.sound.music.volume + 0.5 * elapsed, 0.8);

		if (!selectedSomethin)
		{
			if (controls.UI_UP_P)
				changeItem(-1);

			if (controls.UI_DOWN_P)
				changeItem(1);

			// Touch: tapping an item selects and opens it right away
			var tapped:Bool = false;
			if (TouchUtil.justPressed)
			{
				if (leftItem != null && TouchUtil.overlaps(leftItem))
				{
					curColumn = LEFT;
					tapped = true;
				}
				else if (rightItem != null && TouchUtil.overlaps(rightItem))
				{
					curColumn = RIGHT;
					tapped = true;
				}
				else
				{
					for (i in 0...optionShit.length)
					{
						if (TouchUtil.overlaps(menuItems.members[i]))
						{
							curColumn = CENTER;
							curSelected = i;
							tapped = true;
							break;
						}
					}
				}
				if (tapped) changeItem();
			}

			switch(curColumn)
			{
				case CENTER:
					if(controls.UI_LEFT_P && leftOption != null)
					{
						curColumn = LEFT;
						changeItem();
					}
					else if(controls.UI_RIGHT_P && rightOption != null)
					{
						curColumn = RIGHT;
						changeItem();
					}

				case LEFT:
					if(controls.UI_RIGHT_P)
					{
						curColumn = CENTER;
						changeItem();
					}

				case RIGHT:
					if(controls.UI_LEFT_P)
					{
						curColumn = CENTER;
						changeItem();
					}
			}

			if (controls.BACK)
			{
				selectedSomethin = true;
				FlxG.sound.play(Paths.sound('cancelMenu'));
				MusicBeatState.switchState(new TitleState());
			}

			if (controls.ACCEPT || tapped)
			{
				FlxG.sound.play(Paths.sound('confirmMenu'));
				selectedSomethin = true;

				if (ClientPrefs.data.flashing)
					FlxFlicker.flicker(magenta, 1.1, 0.15, false);

				var item:FlxSprite;
				var option:String;
				switch(curColumn)
				{
					case CENTER:
						option = optionShit[curSelected];
						item = menuItems.members[curSelected];

					case LEFT:
						option = leftOption;
						item = leftItem;

					case RIGHT:
						option = rightOption;
						item = rightItem;
				}

				FlxFlicker.flicker(item, 1, 0.06, false, false, function(flick:FlxFlicker)
				{
					switch (option)
					{
						case 'story_mode':
							MusicBeatState.switchState(new StoryMenuState());
						case 'freeplay':
							MusicBeatState.switchState(new FreeplayState());

						#if MODS_ALLOWED
						case 'mods':
							MusicBeatState.switchState(new ModsMenuState());
						#end

						#if ACHIEVEMENTS_ALLOWED
						case 'achievements':
							MusicBeatState.switchState(new AchievementsMenuState());
						#end

						case 'credits':
							MusicBeatState.switchState(new CreditsState());
						case 'options':
							MusicBeatState.switchState(new OptionsState());
							OptionsState.onPlayState = false;
							if (PlayState.SONG != null)
							{
								PlayState.SONG.arrowSkin = null;
								PlayState.SONG.splashSkin = null;
								PlayState.stageUI = 'normal';
							}
						case 'donate':
							CoolUtil.browserLoad('https://ninja-muffin24.itch.io/funkin');
							selectedSomethin = false;
							item.visible = true;
						default:
							trace('Menu Item ${option} doesn\'t do anything');
							selectedSomethin = false;
							item.visible = true;
					}
				});
				
				for (memb in menuItems)
				{
					if(memb == item)
						continue;

					FlxTween.tween(memb, {alpha: 0}, 0.4, {ease: FlxEase.quadOut});
				}
			}
			else if (controls.justPressed('debug_1'))
			{
				selectedSomethin = true;
				MusicBeatState.switchState(new MasterEditorMenu());
			}
		}

		super.update(elapsed);
	}

	function changeItem(change:Int = 0)
	{
		if(change != 0) curColumn = CENTER;
		curSelected = FlxMath.wrap(curSelected + change, 0, optionShit.length - 1);
		FlxG.sound.play(Paths.sound('scrollMenu'));

		for (item in menuItems)
		{
			item.animation.play('idle');
			item.centerOffsets();
		}

		var selectedItem:FlxSprite;
		switch(curColumn)
		{
			case CENTER:
				selectedItem = menuItems.members[curSelected];
			case LEFT:
				selectedItem = leftItem;
			case RIGHT:
				selectedItem = rightItem;
		}
		selectedItem.animation.play('selected');
		selectedItem.centerOffsets();
	}
}
