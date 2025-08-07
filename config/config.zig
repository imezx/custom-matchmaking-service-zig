const std = @import("std");

pub const Config = struct {
    port: u16 = 8080,
    valkeyAddr: []const u8 = "localhost:6379",
    adminApiKey: []const u8 = "admin",
    logging: bool = true,
};

pub fn loadConfig(allocator: std.mem.Allocator) !Config {
    var cfg = Config{};
    const file_opt = std.fs.cwd().openFile(".env", .{}) catch null;
    if (file_opt) |file| {
        defer file.close();
        var buf_reader = std.io.bufferedReader(file.reader());
        var reader = buf_reader.reader();
        var line_buf: [1024]u8 = undefined;
        while (try reader.readUntilDelimiterOrEof(&line_buf, '\n')) |line| {
            var iter = std.mem.split(u8, line, "=");
            const key = iter.next() orelse continue;
            const value = iter.next() orelse continue;
            if (std.mem.eql(u8, key, "PORT")) {
                cfg.port = try std.fmt.parseInt(u16, value, 10);
            } else if (std.mem.eql(u8, key, "VALKEY_ADDR")) {
                cfg.valkeyAddr = try allocator.dupe(u8, value);
            } else if (std.mem.eql(u8, key, "ADMIN_API_KEY")) {
                cfg.adminApiKey = try allocator.dupe(u8, value);
            } else if (std.mem.eql(u8, key, "LOGGING")) {
                cfg.logging = std.mem.eql(u8, value, "true");
            }
        }
    }
    return cfg;
}
