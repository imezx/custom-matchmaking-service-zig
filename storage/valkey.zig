const std = @import("std");
const okredis = @import("okredis");

pub fn newValkeyClient(addr: []const u8) !okredis.Client {
    const parsed = try std.net.Address.parseIp(addr, 6379);
    var conn = try std.net.tcpConnectToAddress(parsed);
    var client: okredis.Client = undefined;
    try client.init(conn.reader(), conn.writer());
    try client.send(void, .{.PING});
    return client;
}
