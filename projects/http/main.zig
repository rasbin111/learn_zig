const std = @import("std");
const Server = @import("server.zig").Server;
const Request = @import("request.zig");
const Response = @import("response.zig");
const Method = @import("method.zig").Method;

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const server = try Server.init(io);
    var listening = try server.listen();
    const connection = try listening.accept(io);
    defer connection.close(io);

    var request_buffer: [1024]u8 = undefined;
    @memset(request_buffer[0..], 0);

    try Request.read_request(io, connection, request_buffer[0..]);

    const request = Request.parse_request(request_buffer[0..]);

    if (request.met == Method.GET) {
        if (std.mem.eql(u8, request.uri, "/")) {
            try Response.send_200(connection, io);
        } else {
            try Response.send_404(connection, io);
        }
    }
}
