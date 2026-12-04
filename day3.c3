/*
 * Advent of Code 2026 day 3
 * Sample solution demonstrating C3 language and standard library.
 */
import std::io, std::time;

alias ForestMap = Slice2d{char};

fn int? solve1(ForestMap slice)
{
	int cols = (int)slice.xlen;
	int rows = (int)slice.ylen;
	int total = 0;
	slice.@each(;pos, c)
	{
		if EXIT: (c == '#')
		{
			int scan_x = cols - (int)pos.x;
			int scan_y = rows - (int)pos.y;
			int min_scan = min(scan_x, scan_y);
			if (min_scan <= 1) break EXIT;
			for (int i = 1; i < min_scan; i++)
			{
				if (slice.get_coord(pos + { i, 0}) != '#') continue;
				if (slice.get_coord(pos + { 0, i}) != '#') continue;
				if (slice.get_coord(pos + { i, i}) != '#') continue;
				total++;
			}
		}
	};
	return total;
}

fn int? solve2(ForestMap slice)
{
	int cols = (int)slice.xlen;
	int rows = (int)slice.ylen;
	int total = 0;
	slice.@each(;sz[<2>] posz, c)
	{
		int[<2>] pos = (int[<2>])posz;
		if EXIT: (c == '#')
		{
			int scan_x = cols - pos.x;
			int scan_y = rows - pos.y;
			int min_scan = min(scan_x, scan_y);
			if (min_scan <= 1) break EXIT;
			for (int i = 1; i < min_scan; i++)
			{
				int j_max = min(pos.x, rows - pos.y - i - 1);
				for (int j = 0; j <= j_max; j++)
				{
					if (slice.get_coord(pos + { i, j }) != '#') continue;
					if (slice.get_coord(pos + { i - j, i + j }) != '#') continue;
					if (slice.get_coord(pos + { -j, i }) != '#') continue;
					total++;
				}
			}
		}
	};
	return total;
}

fn void main()
{
	io::printn("Advent of code, day 3.");
	char[150][150] map;
	File f = file::open("day3.txt", "rb")!!;
	defer (void)f.close();
	int cols = 0;
	int rows = 0;
	while (try line = io::treadline(&f))
	{
		if (!cols) cols = line.len;
		map[rows++][:cols] = line[:cols];
	}
	ForestMap submap = array::slice2d(&map, 0, cols, 0, rows);
	io::printfn("%s %s", cols, rows);
	@pool()
	{
		// Simple benchmarking with Clock, "mark" returns the last duration and resets the clock
		Clock c = clock::now();
		io::printfn("* Task 1: %d - completed in %s", solve1(submap)!!, c.mark());
		io::printfn("* Task 2: %d - completed in %s", solve2(submap)!!, c.mark());
	};
}