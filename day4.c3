/*
 * Advent of Code 2026 day 1
 * Sample solution demonstrating C3 language and standard library.
 */
import std::io, std::time, std::sort;

// Naive solve.
const MAX_LINE = 16;
fn int solve_line(String s)
{
	int max = s.len;
	assert(max <= MAX_LINE);
	char[MAX_LINE] buffer;
	for OUTER: (int x = 1; x <= s.len; x++)
	{
		buffer[:max] = s[..];
		String comparison = (String)buffer[0:x];
		for (int i = x; i < max; i += x)
		{
			int left = min(max - i, x);
			String diff1 = comparison[:left];
			String diff2 = s[i:left];
			for (int j = 0; j < left; j++)
			{
				char a = diff1[j];
				if (a == '?')
				{
					comparison[j] = diff2[j];
					continue;
				}
				char b = diff2[j];
				if (b == '?') continue;
				if (b != a) continue OUTER;
			}
		}
		return x;
	}
	abort("No result found");
}

fn long? solve1()
{
	File f = file::open("day4.txt", "rb")!;
	defer (void)f.close();
	long total = 0;
	while (try line = io::treadline(&f))
	{
		total += solve_line(line);
	}
	return total;
}

// A bit nicer solve, not very efficient though.
fn long? solve2()
{
	File f = file::open("day4.txt", "rb")!;
	defer (void)f.close();

	// Collect the lines
	DString string;
	string.tinit();
	while (try line = io::treadline(&f))
	{
		string.append(line);
	}

	// Grab the string
	String s = string.str_view();
	int max = s.len;
	for OUTER: (int i = 1; i < max; i++)
	{
		for (int start = 0; start < i; start++)
		{
			char last = '?';
			for (int j = start; j < max; j += i)
			{
				char current = s[j];
				if (current == '?') continue;
				if (last == '?' || current == last)
				{
					last = current;
					continue;
				}
				continue OUTER;
			}
		}
		return i;
	}
	unreachable();
}


fn void main()
{
	io::printn("Advent of code, day 4.");
	@pool()
	{
		// Simple benchmarking with Clock, "mark" returns the last duration and resets the clock
		Clock c = clock::now();
		io::printfn("* Task 1: %d - completed in %s", solve1()!!, c.mark());
		io::printfn("* Task 2: %d - completed in %s", solve2()!!, c.mark());
	};
}