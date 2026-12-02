/*
 * Advent of Code 2026 day 2
 * Sample solution demonstrating C3 language and standard library.
 */
import std::io, std::time;

const int[256] TRANSLATION = {
	[0..255] = -1,
	['r'] = 0,
	['o'] = 1,
	['y'] = 2,
	['g'] = 3,
	['b'] = 4,
	['v'] = 5,
};

fn int? solve1()
{
	int current = 0;
	int steps = 0;
	char[] path = file::load_temp("day2.txt")!;
	foreach (instr : path)
	{
		int order = TRANSLATION[instr];
		int diff = order - current;
		steps += diff == 0 ? 6 : (6 + diff) % 6;
		//io::printfn("%c: diff: %s steps: %s", instr, diff, steps);
		current = order;
	}
	return steps;
}

fn int? solve2()
{
	char[] path = file::load_temp("day2.txt")!;
	int[6] amount_of_each;
	foreach (instr : path)
	{
		amount_of_each[TRANSLATION[instr]]++;
	}
	int steps = amount_of_each[0] * 6;
	int prev = 0;
	foreach_r (int i, amount : amount_of_each)
	{
		if (!amount || !i) continue;
		steps += (i - prev + 6) % 6;
		amount--;
		steps += 6 * amount;
		prev = i;
	}
	return steps;
}


fn void main()
{
	io::printn("Advent of code, day 2.");
	@pool()
	{
		// Simple benchmarking with Clock, "mark" returns the last duration and resets the clock
		Clock c = clock::now();
		io::printfn("* Task 1: %d - completed in %s", solve1()!!, c.mark());
		io::printfn("* Task 2: %d - completed in %s", solve2()!!, c.mark());
	};
}