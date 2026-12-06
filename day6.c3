/*
 * Advent of Code 2026 day 6
 * Sample solution demonstrating C3 language and standard library.
 */
import std::io, std::time, std::collections, std::math;

struct Connections
{
	int[4] connection;
	int count;
}

fn void attach(Connections* c, int connection)
{
	c.connection[c.count++] = connection;
}

fn int dist(Connections[] c, int connection) => @pool()
{
	List{int} queue;
	int[2500] distance;
	distance[..] = -1;

	queue.push(connection);
	distance[connection] = 0;
	int max_distance = 0;

	while (try loc = queue.pop_first())
	{
		int d = distance[loc];
		if (d > max_distance) max_distance = d;

		foreach (con : c[loc].connection[:c[loc].count])
		{
			if (distance[con] != -1) continue;
			distance[con] = d + 1;
			queue.push(con);
		}
	}
	return max_distance;
}

fn void? hookup(Connections[] c)
{
	File f = file::open("day6.txt", "rb")!;
	defer (void)f.close();
	while (try line = io::treadline(&f))
	{
		String[] a = line.tsplit("-");
		int val = a[0].to_int()!;
		foreach (b : a[1].tsplit(","))
		{
			int val_b = b.to_int()!;
			attach(&c[val_b], val);
			attach(&c[val], val_b);
		}
	}
}

fn long? solve1()
{
	Connections[] entries = mem::temp_array(Connections, 2500);
	hookup(entries)!;
	int best = int::max;
	int selected = -1;
	foreach (int i, c : entries)
	{
		if (!c.connection[0]) continue;
		int distance = dist(entries, i);
		if (distance < best)
		{
			best = distance;
			selected = i;
		}
	}
	return selected;
}

struct QueueEntry
{
	int id;
	int[<2>] pos;
}

fn void dist_all(int[] distance, Connections[] c, int connection) => @pool()
{
	List{int} queue;
	distance[..] = -1;

	queue.push(connection);
	distance[connection] = 0;
	while (try loc = queue.pop_first())
	{
		int d = distance[loc];
		foreach (con : c[loc].connection[:c[loc].count])
		{
			if (distance[con] != -1) continue;
			distance[con] = d + 1;
			queue.push(con);
		}
	}
}

alias CandidateXyList = List{int[<2>]};

fn bool has_adjacent(CandidateXyList* list, int[<2>] p)
{
	foreach (q : *list)
	{
		if (math::abs(p.x - q.x) + math::abs(p.y - q.y) == 1) return true;
	}
	return false;
}

fn String? solve2()
{
	Connections[] entries = mem::temp_array(Connections, 2500);
	hookup(entries)!;

	List{int} queue;
	int[2500] distance_1, distance_2, distance_3;
	dist_all(&distance_1, entries, 1);
	dist_all(&distance_2, entries, 2);
	dist_all(&distance_3, entries, 3);

	int[<2>][3] anchor = { { 47, 30 }, { 29, 59 }, { 56, 35 } };

	int[][3] d = { &distance_1, &distance_2, &distance_3 };

	CandidateXyList[] cand = mem::temp_array(CandidateXyList, 2500);

	// Create all candidate xy posibilities.
	foreach (n, &c : entries)
	{
		if (!c.count) continue;
		for (int x = 0; x <= 70; x++)
		{
			for NEXT: (int y = 0; y <= 70; y++)
			{
				for (int a = 0; a < 3; a++)
				{
					if (math::abs(x - anchor[a].x) + math::abs(y - anchor[a].y) != d[a][n]) continue NEXT;
				}
				cand[n].push({ x, y });
			}
		}
	}

	// Let's prune candidate xy positions that can't be true.
	bool changed = true;
	while (changed)
	{
		changed = false;
		foreach (n, &c : entries)
		{
			CandidateXyList* list = &cand[n];
			for (sz i = list.len() - 1; i >= 0; i--)
			{
				int[<2>] p = list.get(i);
				foreach (m : c.connection[:c.count])
				{
					if (has_adjacent(&cand[m], p)) continue;
					// Prune what can't be right.
					list.remove_at(i);
					changed = true;
					break;
				}
			}
		}
	}

	// Hopefully we converge
	if (cand[2026].len() != 1) return string::tformat("%d candidates left", cand[2026].len());
	int[<2>] p = cand[2026][0];
	return string::tformat("%d,%d", p.x, p.y);
}


fn void main()
{
	io::printn("Advent of code, day 6.");
	@pool()
	{
		// Simple benchmarking with Clock, "mark" returns the last duration and resets the clock
		Clock c = clock::now();
		io::printfn("* Task 1: %d - completed in %s", solve1()!!, c.mark());
		io::printfn("* Task 2: %s - completed in %s", solve2()!!, c.mark());
	};
}