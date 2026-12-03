# vim:set ft= ts=4 sw=4 et fdm=marker:

use t::RX 'no_plan';

repeat_each(1);
run_tests();

__DATA__

=== TEST 1: match resumed after yielding in vars
--- config
    location /t {
        content_by_lua_block {
            local radix = require("resty.radixtree")
            local rx = radix.new({
                {
                    paths = "/api/v1/orders/*",
                    metadata = "orders",
                    vars = {
                        {"x", "==", "1"},
                    },
                },
                {
                    paths = "/api/v1/*",
                    metadata = "api",
                },
                {
                    paths = "/static/*",
                    metadata = "static",
                },
                {
                    paths = "/*",
                    metadata = "root",
                },
            })

            local slow_vars = setmetatable({}, {
                __index = function()
                    ngx.sleep(0.05)
                    return nil
                end
            })

            local th1 = ngx.thread.spawn(function()
                return rx:match("/api/v1/orders/1", {vars = slow_vars})
            end)

            ngx.sleep(0.01)

            local th2 = ngx.thread.spawn(function()
                return rx:match("/static/a.js", {vars = {}})
            end)

            local _, res1 = ngx.thread.wait(th1)
            local _, res2 = ngx.thread.wait(th2)
            ngx.say(res1)
            ngx.say(res2)
        }
    }
--- request
GET /t
--- no_error_log
[error]
--- response_body
api
static



=== TEST 2: dispatch resumed after yielding in filter_fun
--- config
    location /t {
        content_by_lua_block {
            local radix = require("resty.radixtree")
            local seen = {}
            local rx = radix.new({
                {
                    paths = "/aa",
                    filter_fun = function(vars, opts, ctx)
                        if ctx.slow then
                            ngx.sleep(0.05)
                        end
                        return false
                    end,
                    handler = function() end,
                },
                {
                    paths = "/aa",
                    filter_fun = function(vars, opts, ctx)
                        seen[#seen + 1] = ctx.name
                        return true
                    end,
                    handler = function(ctx)
                        ctx.hit = true
                    end,
                },
            })

            local ctx1 = {name = "c1", slow = true}
            local ctx2 = {name = "c2"}

            local th1 = ngx.thread.spawn(function()
                return rx:dispatch("/aa", {}, ctx1)
            end)

            ngx.sleep(0.01)

            local th2 = ngx.thread.spawn(function()
                return rx:dispatch("/aa", {}, ctx2)
            end)

            ngx.thread.wait(th1)
            ngx.thread.wait(th2)
            ngx.say(table.concat(seen, ","))
            ngx.say(ctx1.hit, " ", ctx2.hit)
        }
    }
--- request
GET /t
--- no_error_log
[error]
--- response_body
c2,c1
true true
