const std = @import("std");
const matchmaker = @import("../../matchmaker.zig");
const valkey = @import("../../storage/valkey.zig");
const config = @import("../../config/config.zig");
const http = std.http;

pub fn healthCheck(res: *http.Server.Response) !void {
    try res.respond("OK", .{ .status = .ok });
}

pub fn apiKeysHandler(res: *http.Server.Response, mm: *matchmaker.Matchmaker) !void {
    // TODO: Implement create, update, etc., based on method
    switch (res.request.method) {
        .POST => {
            // Create new API key
        },
        .GET => {
            // List API keys
        },
        .PUT => {
            // Update API key
        },
        .DELETE => {
            // Revoke API key
        },
        else => {
            try res.respond("Method Not Allowed", .{ .status = .method_not_allowed });
        },
    }
}

pub fn matchmakingHandler(res: *http.Server.Response, mm: *matchmaker.Matchmaker) !void {
    // TODO: Implement join queue, cancel, status
    switch (res.request.method) {
        .POST => {
            // Join queue
        },
        .GET => {
            // Get queue status
        },
        .DELETE => {
            // Cancel queue
        },
        else => {
            try res.respond("Method Not Allowed", .{ .status = .method_not_allowed });
        },
    }
}
// TODO: Add middleware equivalents for auth and ratelimit
pub fn authMiddleware(res: *http.Server.Response, mm: *matchmaker.Matchmaker) !void {
    // TODO: Implement auth check
    // TODO: Check API key in request headers
    const api_key = res.request.headers.get("X-API-Key");
    if (api_key) |key| {
        // TODO: Check API key against Valkey
        var client = try valkey.newValkeyClient(config.cfg.valkeyAddr);
        defer client.close();
        const api_key_val = try client.get(key);
        if (api_key_val) |key_val| {
            if (std.mem.eql(u8, key_val, config.cfg.apiKey)) {
                return;
            } else {
                try res.respond("Unauthorized", .{ .status = .unauthorized });
            }
        } else {
            try res.respond("Unauthorized", .{ .status = .unauthorized });
        }
    } else {
        try res.respond("Unauthorized", .{ .status = .unauthorized });
    }
}
