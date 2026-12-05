/*
 * Advent of Code 2026 day 5
 * Sample solution demonstrating C3 language and standard library.
 */
import std::io, std::time, std::collections;

enum InstructionKind
{
	APPEND,
	MULTIPLY,
	DIVIDE,
	REPLACE,
	OCTAL,
	BACKSPACE,
}

struct Instruction
{
	InstructionKind kind;
	int arg;
	int arg2;
}

struct Explore
{
	Instruction i;
	int number;
}

alias InstructionList = List{Instruction};
alias ExploreMap = HashMap{int, bool};

fn int execute(Instruction i, int current)
{
	switch (i.kind)
	{
		case APPEND:
			return current * 10 + i.arg;
		case MULTIPLY:
			return current * i.arg;
		case DIVIDE:
			return current / i.arg;
		case REPLACE:
			int total = 0;
			if (!current) return i.arg == 0 ? i.arg2 : 0;
			for (int j = 1; current; j *= 10)
			{
				int value = current % 10;
				current = current / 10;
				if (value == i.arg) value = i.arg2;
				total += j * value;
			}
			return total;
		case OCTAL:
			int total = 0;
			for (int j = 1; current; j *= 10)
			{
				int value = current % 8;
				current = current / 8;
				total += j * value;
			}
			return total;
		case BACKSPACE: return current / 10;
	}
}

fn InstructionList? load_instructions()
{
	String f = (String)file::load_temp("day5.txt")!;
	InstructionList list;
	foreach (s : f.tsplit(" "))
	{
		switch
		{
			case s.starts_with("[*"):
				list.push({ .kind = MULTIPLY, .arg = s[2..^2].to_int()! });
			case s.starts_with("[/"):
				list.push({ .kind = DIVIDE, .arg = s[2..^2].to_int()! });
			case s == "[oct]":
				list.push({ .kind = OCTAL });
			case s == "[bksp]":
				list.push({ .kind = BACKSPACE });
			case @ok(s.index_of("->")):
				String[] parts = s.tsplit("->");
				assert(parts.len == 2);
				list.push({ .kind = REPLACE, .arg = parts[0][1..].to_int()!, .arg2 = parts[1][..^2].to_int()! });
			default:
				list.push({ .kind = APPEND, .arg = s[1..^2].to_int()! });
		}
	}
	return list;
}

fn long? solve1()
{
	InstructionList list = load_instructions()!;

	ExploreMap number_map;
	foreach (a : list)
	{
		int number = execute(a, 0);
		foreach (b : list)
		{
			int number2 = execute(b, number);
			foreach (c : list)
			{
				int number3 = execute(c, number2);
				number_map[number3] = true;
			}
		}
	}
	long total = 0;
	foreach (i : number_map.tkeys())
	{
		total += i;
	}
	return total;
}

fn void explore(ExploreMap* map, InstructionList list, int number)
{
	List{Explore} paths;
	foreach (i : list)
	{
		paths.push({ i, number });
	}
	while (try e = paths.pop())
	{
		int number2 = execute(e.i, e.number);
		if (number2 > 9999) continue;
		// Is this path already set as explored? If so we skip.
		if (map.set(number2, true)) continue;
		foreach (i : list)
		{
			paths.push({ i, number2 });
		}
	}
}

fn long? solve2()
{
	InstructionList list = load_instructions()!;
	ExploreMap number_map;

	explore(&number_map, list, 0);
	long total = 0;
	foreach (i : number_map.tkeys())
	{
		total += i;
	}
	return total;
}


fn void main()
{
	io::printn("Advent of code, day 5.");
	@pool()
	{
		// Simple benchmarking with Clock, "mark" returns the last duration and resets the clock
		Clock c = clock::now();
		io::printfn("* Task 1: %d - completed in %s", solve1()!!, c.mark());
		io::printfn("* Task 2: %d - completed in %s", solve2()!!, c.mark());
	};
}