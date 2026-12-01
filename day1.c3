/*
 * Advent of Code 2025 day 1
 * Sample solution demonstrating C3 language and standard library.
 */
import std::io, std::time, std::sort;

struct Entry
{
	int index;
	int frequency;
}

fn int entry_sort(Entry* a, Entry *b)
{
	switch
	{
		case a.frequency < b.frequency: return 1;
		case b.frequency < a.frequency: return -1;
		default: return 0;
	}
}

fn long? solve1()
{
	Entry[1000] entries;
	foreach (int i, &e : entries) e.index = i;
	File f = file::open("day1.txt", "rb")!;
	defer (void)f.close();
	while (try line = io::treadline(&f))
	{
		entries[line.to_int()!].frequency++;
	}
	sort::quicksort(&entries, &entry_sort);
	return (long)entries[0].index * entries[1].index * entries[2].index;
}

fn long? solve2()
{
	Entry[1000] entries;
	foreach (int i, &e : entries) e.index = i;
	File f = file::open("day1.txt", "rb")!;
	defer (void)f.close();
	while (try line = io::treadline(&f))
	{
		entries[line.to_int()!].frequency++;
	}
	sort::quicksort(&entries, &entry_sort);
	foreach_r (i, &e : entries)
	{
		if (e.frequency > 0)
		{
			return (long)entries[i].index * entries[i - 1].index * entries[i - 2].index;
		}
	}
	unreachable();
}

fn void main()
{
	io::printn("Advent of code, day 1.");
	@pool()
	{
		// Simple benchmarking with Clock, "mark" returns the last duration and resets the clock
		Clock c = clock::now();
		io::printfn("* Task 1: %d - completed in %s", solve1()!!, c.mark());
		io::printfn("* Task 2: %d - completed in %s", solve2()!!, c.mark());
	};
}