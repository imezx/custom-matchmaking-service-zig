const std = @import("std");
const okredis = @import("okredis");
const crypto = std.crypto;

pub const APIKey = struct { key: []u8, rateLimit: u32 };

pub const Service = struct {
    client: okredis.Client,
    allocator: std.mem.Allocator,

    pub fn init(client: okredis.Client, allocator: std.mem.Allocator) Service {
        return .{ .client = client, .allocator = allocator };
    }

    pub fn generateSecureKey(self: *Service) ![]u8 {
        var buf: [32]u8 = undefined;
        crypto.random.bytes(&buf);
        return try std.fmt.allocPrint(self.allocator, "{x}", .{std.fmt.fmtSliceHexLower(&buf)});
    }

    pub fn createKey(self: *Service, rateLimit: u32) !APIKey {
        const key = try self.generateSecureKey();
        // TODO: Store in Valkey, e.g., try self.client.send(void, .{.HSET, "apikeys", key, rateLimit});
        return APIKey{ .key = key, .rateLimit = rateLimit };
    }
    // Add update, list, revoke methods
    pub fn updateKey(self: *Service, key: []u8, rateLimit: u32) !void {
        // TODO: Update in Valkey, e.g., try self.client.send(void, .{.HSET, "apikeys", key, rateLimit});
    }
    pub fn listKeys(self: *Service) ![]APIKey {
        // TODO: List keys from Valkey, e.g., try self.client.send([][]u8, .{.HGETALL, "apikeys"});
        return &.{};
    }
    pub fn revokeKey(self: *Service, key: []u8) !void {
        // TODO: Revoke key in Valkey, e.g., try self.client.send(void, .{.HDEL, "apikeys", key});
    }
};
