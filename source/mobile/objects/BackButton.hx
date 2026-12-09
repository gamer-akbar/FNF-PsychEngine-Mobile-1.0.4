package mobile.objects;

import flixel.group.FlxSpriteGroup;
import flixel.text.FlxText;
import flixel.util.FlxColor;
import flixel.util.FlxSpriteUtil;

/**
 * Round "B" button for the top left corner of menus. Tap it to leave the menu.
 */
class BackButton extends FlxSpriteGroup
{
	public var hit:FlxSprite;

	public function new(x:Float = 16, y:Float = 64, size:Int = 96)
	{
		super();

		var c:Float = size / 2;
		hit = new FlxSprite(x, y).makeGraphic(size, size, FlxColor.TRANSPARENT, true);
		FlxSpriteUtil.drawCircle(hit, c, c, c - 2, 0xFFFFFFFF);
		FlxSpriteUtil.drawCircle(hit, c, c, c - 6, 0xCC000000);
		add(hit);

		var label:FlxText = new FlxText(x, y + (size * 0.17), size, "B", Std.int(size * 0.5));
		label.setFormat(Paths.font("vcr.ttf"), Std.int(size * 0.5), FlxColor.WHITE, CENTER);
		add(label);

		scrollFactor.set();
	}
}
