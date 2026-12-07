/*
 * Advent of Code 2026 day 7
 * Sample solution demonstrating C3 language and standard library.
 */
import std::io, std::time, std::collections, std::math;

excuse INVALID_INSTR, RECURSIVE_INSTR, SOLVE_FAILED;

enum Instruction
{
	AT,
	OFFSET,
	BETWEEN,
}

enum Status
{
	NOT_RESOLVED,
	RESOLVING,
	RESOLVED,
	POISONED,
}
struct Decl
{
	String name;
	Status status;
	Instruction instr;
	int[<2>] pos;
	String[2] betweens;
	String from;
	int[<2>] offset;
	int multiply;
}

alias DeclMap = HashMap{String, Decl*};
fn void? parse(DeclMap* map)
{
	File f = file::open("day7.txt", "rb")!;
	defer (void)f.close();
	while (try line = io::treadline(&f))
	{
		String[] a = line.tsplit(" is ");
		String name = a[0];
		String rest = a[1];
		Decl* decl @noinit;
		switch
		{
			case rest.starts_with("at "):
				String[] pos_string = rest[3..].tsplit(",");
				int[<2>] pos = { pos_string[0].to_int()!, pos_string[1].to_int()! };
				decl = mem::tnew(Decl, { .name = name, .pos = pos, .instr = AT, .status = RESOLVED });
			case rest.starts_with("between "):
				String[] between = rest["between ".len..].tsplit(" and ");
				decl = mem::tnew(Decl, { .name = name, .betweens = between[:2], .instr = BETWEEN });
			case rest.starts_with("+") || rest.starts_with("-"):
				String[] from = rest.tsplit(" from ");
				String[] offset = from[0].tsplit(",");
				decl = mem::tnew(Decl, { .name = name, .instr = OFFSET, .from = from[1], .offset = { offset[0].to_int()!, offset[1].to_int()! }});
			default:
				unreachable("Invalid data");
		}
		map.[name] = decl;
	}
}

fn Decl*? resolve_by_name(DeclMap* map, String name)
{
	Decl* decl = map.get(name)!;
	resolve(map, decl);
	if (decl.status == POISONED) return INVALID_INSTR~;
	return decl;
}

fn void? resolve_internal(DeclMap* map, Decl* decl)
{
	switch (decl.status)
	{
		case RESOLVED: return;
		case POISONED: return INVALID_INSTR~;
		case RESOLVING: return RECURSIVE_INSTR~;
		default: break;
	}
	decl.status = RESOLVING;
	switch (decl.instr)
	{
		case AT:
			unreachable("Should already be resolved");
		case OFFSET:
			Decl* from = resolve_by_name(map, decl.from)!;
			decl.pos = from.pos + decl.offset;
			decl.instr = AT;
		case BETWEEN:
			Decl* a = resolve_by_name(map, decl.betweens[0])!;
			Decl* b = resolve_by_name(map, decl.betweens[1])!;
			decl.pos = (a.pos + b.pos) / 2;
			decl.instr = AT;
	}
	decl.status = RESOLVED;
}

fn void resolve(DeclMap* map, Decl* decl)
{
	if (catch resolve_internal(map, decl))
	{
		decl.status = POISONED;
	}
}

fn String? solve1()
{
	DeclMap map;
	parse(&map)!;
	foreach (key : map.tkeys())
	{
		Decl*? decl = map.get(key);
		if (catch decl) continue;
		resolve(&map, decl);
		if (decl.status == POISONED) continue;
	};
	Decl* decl = map.get("SHOVEL")!!;
	return string::tformat("%d,%d", ...decl.pos);
}


alias IdMapping = HashMap{String, int};
fn int get_id(IdMapping* mapping, String name)
{
	if (try id = mapping.get(name)) return id;
	int id = (int)mapping.len();
	defer mapping.[name] = id;
	return id;
}

fn String? solve2()
{
	// Darn, we need to make a linear equation and solve it for as many
	// variables as possible.
	double[1000][] lines = mem::temp_array(double[1000], 1000);
	double[<2>][1000] values;
	File f = file::open("day7.txt", "rb")!;
	defer (void)f.close();
	HashMap{String, int} mapping;
	int current_line = 0;
	while (try line = io::treadline(&f))
	{
		String[] a = line.tsplit(" is ");
		String name = a[0];
		String rest = a[1];
		int id = get_id(&mapping, name);
		switch
		{
			case rest.starts_with("at "):
				String[] pos_string = rest[3..].tsplit(",");
				int[<2>] pos = { pos_string[0].to_int()!, pos_string[1].to_int()! };
				lines[current_line][id] = 1;
				values[current_line] = pos;
			case rest.starts_with("between "):
				String[] between = rest["between ".len..].tsplit(" and ");
				int between1 = get_id(&mapping, between[0]);
				int between2 = get_id(&mapping, between[1]);
				assert(between1 != between2);
				lines[current_line][id] = -2;
				lines[current_line][between1] = 1;
				lines[current_line][between2] = 1;
			case rest.starts_with("+") || rest.starts_with("-"):
				String[] from = rest.tsplit(" from ");
				String[] offset = from[0].tsplit(",");
				assert(from[1] != name);
				lines[current_line][id] = 1;
				lines[current_line][get_id(&mapping, from[1])] = -1;
				values[current_line] = { offset[0].to_int()!, offset[1].to_int()! };
			default:
				unreachable("Invalid data");
		}
		current_line++;
	}
	int n = current_line;
	int vars = (int)mapping.len();

	// Solve the linear equation.
	int[1000] pivot_row = { [0..999] = -1 };
	int row = 0;
	for (int col = 0; col < vars && row < n; col++)
	{
		int pivot = row;
		for (int r = row + 1; r < n; r++)
		{
			if (math::abs(lines[r][col]) > math::abs(lines[pivot][col])) pivot = r;
		}
		if (math::abs(lines[pivot][col]) < 1e-9) continue;
		@swap(lines[row], lines[pivot]);
		@swap(values[row], values[pivot]);

		for (int r = 0; r < n; r++)
		{
			if (r == row) continue;
			double factor = lines[r][col] / lines[row][col];
			if (factor == 0) continue;
			for (int c = col; c < vars; c++) lines[r][c] -= factor * lines[row][c];
			values[r] -= factor * values[row];
		}
		pivot_row[col] = (int)row;
		row++;
	}

	// Grab X
	int x = mapping.get("X")!;
	int r = pivot_row[x];
	if (r < 0) return SOLVE_FAILED~;
	for (int c = 0; c < vars; c++)
	{
		if (c != x && math::abs(lines[r][c]) > 1e-9) return SOLVE_FAILED~;
	}
	double[<2>] p = values[r] / lines[r][x];
	return string::tformat("%.0f,%.0f", p[0], p[1]);
}

fn void main()
{
	io::printn("Advent of code, day 7.");
	@pool()
	{
		// Simple benchmarking with Clock, "mark" returns the last duration and resets the clock
		Clock c = clock::now();
		io::printfn("* Task 1: %s - completed in %s", solve1()!!, c.mark());
		io::printfn("* Task 2: %s - completed in %s", solve2()!!, c.mark());
	};
}