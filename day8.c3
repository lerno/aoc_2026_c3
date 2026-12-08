/*
 * Advent of Code 2026 day 8
 * Sample solution demonstrating C3 language and standard library.
 */
import std::io, std::time, std::sort, std::math;

fn String? solve1()
{
	File f = file::open("day8.txt", "rb")!;
	defer (void)f.close();
	String seed = io::treadline(&f)!["Seed: ".len..];
	int start = io::treadline(&f)["Password start: ".len..].to_int()!;
	int len = io::treadline(&f)["Password length: ".len..].to_int()!;
	int pw_len = start + len;
	DString s;
	s.append(seed);
	for (int i = 0; s.len() <= pw_len; i++)
	{
		String part = s.str_view()[i:i + 1];
		foreach_r (c : part)
		{
			s.append(c);
		}
	}
	return s.str_view()[start - 1:len];
}

fn String? solve2()
{
	File f = file::open("day8.txt", "rb")!;
	defer (void)f.close();
	String seed = io::treadline(&f)!["Seed: ".len..];
	long start = 100000000000000 + io::treadline(&f)["Password start: ".len..].to_int()!;
	long len = io::treadline(&f)["Password length: ".len..].to_int()!;
	long pw_len = start + len;

	// Fundamental insight: elements at (N * N + N) / 2 are determined by the elements at N
	// We only need to look at the square of the elements
	long necessary_len = (long)math::sqrt(pw_len) * 4;
	DString s;
	s.append(seed);
	for (int i = 0; s.len() <= necessary_len; i++)
	{
		String part = s.str_view()[i:i + 1];
		foreach_r (c : part)
		{
			s.append(c);
		}
	}

	// Reconstruct the end
	long start_i = (long)math::round(math::sqrt(2 * (start - seed.len) + 1) + 0.5) - 2;
	long x = (start_i * start_i + start_i) / 2 + (long)seed.len;
	DString end;
	String part = s.str_view()[start_i:start_i + 1];
	foreach_r (c : part)
	{
		end.append(c);
	}
	part = s.str_view()[start_i + 1:start_i + 2];
	foreach_r (c : part)
	{
		end.append(c);
	}

	// Now we can just grab the part we created.
	return end.str_view()[start - x - 1:len];
}


fn void main()
{
	io::printn("Advent of code, day 8.");
	@pool()
	{
		// Simple benchmarking with Clock, "mark" returns the last duration and resets the clock
		Clock c = clock::now();
		io::printfn("* Task 1: %s - completed in %s", solve1()!!, c.mark());
		io::printfn("* Task 2: %s - completed in %s", solve2()!!, c.mark());
	};
}