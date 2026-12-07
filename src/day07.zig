const std = @import("std");
const z3 = @import("utils/z3.zig");
const print = std.debug.print;

const input = @embedFile("data/day07.in");

const Pos = struct {
    x: isize,
    y: isize,

    fn from(str: []const u8) ?@This() {
        const parts = std.mem.cutScalar(u8, str, ',') orelse return null;
        return Pos{
            .x = std.fmt.parseInt(isize, parts[0], 10) catch return null,
            .y = std.fmt.parseInt(isize, parts[1], 10) catch return null,
        };
    }
};

fn mkVar(ctx: z3.Z3_context, arena: std.mem.Allocator, axis: u8, name: []const u8) !z3.Z3_ast {
    const s = try std.fmt.allocPrint(arena, "{c}_{s}", .{ axis, name });
    const z = try arena.dupeSentinel(u8, s, 0);
    return z3.Z3_mk_const(ctx, z3.Z3_mk_string_symbol(ctx, z.ptr), z3.Z3_mk_real_sort(ctx));
}

fn eval(ctx: z3.Z3_context, model: z3.Z3_model, ast: z3.Z3_ast) !f64 {
    var out: z3.Z3_ast = undefined;
    _ = z3.Z3_model_eval(ctx, model, ast, true, &out);

    const s = std.mem.span(z3.Z3_get_numeral_string(ctx, out));

    if (std.mem.cutScalar(u8, s, '/')) |p| {
        return try std.fmt.parseFloat(f64, p[0]) / try std.fmt.parseFloat(f64, p[1]);
    }
    return try std.fmt.parseFloat(f64, s);
}

pub fn main(init: std.process.Init) !void {
    const arena = init.arena.allocator();
    var it = std.mem.tokenizeScalar(u8, input, '\n');

    const cfg = z3.Z3_mk_config();
    const ctx = z3.Z3_mk_context(cfg);
    z3.Z3_del_config(cfg);
    defer z3.Z3_del_context(ctx);

    const solver = z3.Z3_mk_solver(ctx);
    z3.Z3_solver_inc_ref(ctx, solver);
    defer z3.Z3_solver_dec_ref(ctx, solver);

    while (it.next()) |line| {
        var lit = std.mem.splitScalar(u8, line, ' ');
        var instr: std.ArrayList([]const u8) = .empty;

        while (lit.next()) |word| {
            try instr.append(arena, word);
        }

        const key = instr.items[0];

        if (std.mem.eql(u8, instr.items[2], "at")) {
            const p = Pos.from(instr.items[3]).?;

            const k_var_x = try mkVar(ctx, arena, 'x', key);
            const k_var_y = try mkVar(ctx, arena, 'y', key);
            const val_x = z3.Z3_mk_real(ctx, @intCast(p.x), 1);
            const val_y = z3.Z3_mk_real(ctx, @intCast(p.y), 1);

            z3.Z3_solver_assert(ctx, solver, z3.Z3_mk_eq(ctx, k_var_x, val_x));
            z3.Z3_solver_assert(ctx, solver, z3.Z3_mk_eq(ctx, k_var_y, val_y));
        } else if (std.mem.eql(u8, instr.items[2], "between")) {
            const left = instr.items[3];
            const right = instr.items[5];

            for ([_]u8{ 'x', 'y' }) |axis| {
                const k_var = try mkVar(ctx, arena, axis, key);
                const l_var = try mkVar(ctx, arena, axis, left);
                const r_var = try mkVar(ctx, arena, axis, right);

                const sum = z3.Z3_mk_add(ctx, 2, &[_]z3.Z3_ast{ l_var, r_var });
                const mid = z3.Z3_mk_div(ctx, sum, z3.Z3_mk_real(ctx, 2, 1));
                z3.Z3_solver_assert(ctx, solver, z3.Z3_mk_eq(ctx, k_var, mid));
            }
        } else {
            const p = Pos.from(instr.items[2]).?;
            const right = instr.items[4];

            for ([_]u8{ 'x', 'y' }) |axis| {
                const k_var = try mkVar(ctx, arena, axis, key);
                const offset: c_int = @intCast(if (axis == 'x') p.x else p.y);
                const l_var = z3.Z3_mk_real(ctx, offset, 1);
                const r_var = try mkVar(ctx, arena, axis, right);

                const args = [_]z3.Z3_ast{ l_var, r_var };
                const sum = z3.Z3_mk_add(ctx, 2, &args);
                z3.Z3_solver_assert(ctx, solver, z3.Z3_mk_eq(ctx, k_var, sum));
            }
        }
    }

    _ = z3.Z3_solver_check(ctx, solver);

    const model = z3.Z3_solver_get_model(ctx, solver);
    z3.Z3_model_inc_ref(ctx, model);
    defer z3.Z3_model_dec_ref(ctx, model);

    const targets = [_][]const u8{ "SHOVEL", "X" };
    for (targets, 1..) |name, part| {
        const x = try eval(ctx, model, try mkVar(ctx, arena, 'x', name));
        const y = try eval(ctx, model, try mkVar(ctx, arena, 'y', name));
        print("p{d}: {d},{d}\n", .{ part, x, y });
    }
}
