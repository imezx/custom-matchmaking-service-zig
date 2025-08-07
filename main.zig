const std = @import("std");
const http = std.http;
const log = std.log;
const okredis = @import("okredis");
const matchmaker = @import("matchmaker.zig");
const config = @import("config/config.zig");
const valkey = @import("storage/valkey.zig");
const handlers = @import("api/handlers/handlers.zig");

pub fn main() !void {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    const cfg = try config.loadConfig(allocator);
    var client = try valkey.newValkeyClient(cfg.valkeyAddr);
    defer client.close();

    var mm = matchmaker.Matchmaker.init(client, allocator);

    var server = std.http.Server.init(allocator, .{ .reuse_address = true });
    defer server.deinit();
    const address = try std.net.Address.parseIp("0.0.0.0", cfg.port);
    try server.listen(address);

    while (true) {
        var arena = std.heap.ArenaAllocator.init(allocator);
        defer arena.deinit();
        var res = try server.accept(.{ .allocator = arena.allocator() });
        defer res.reset();

        const path = res.request.target;
        if (std.mem.eql(u8, path, "/health")) {
            try handlers.healthCheck(&res);
        } else if (std.mem.startsWith(u8, path, "/api/v1/apikeys")) {
            try handlers.apiKeysHandler(&res, &mm);
        } else if (std.mem.startsWith(u8, path, "/api/v1/queue")) {
            try handlers.matchmakingHandler(&res, &mm);
        } else {
            try res.respond("Not Found", .{ .status = .not_found });
        }
    }
}
