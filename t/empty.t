# vim:set ft= ts=4 sw=4 et fdm=marker:

use t::RX 'no_plan';

repeat_each(1);
run_tests();

__DATA__

=== TEST 1: isempty() on empty router
--- config
    location /t {
        content_by_lua_block {
            local radix = require("resty.radixtree")
            local rx = radix.new({})
            ngx.say(rx:isempty())
        }
    }
--- request
GET /t
--- response_body
true
--- no_error_log
[error]



=== TEST 2: isempty on router with simple path
--- config
    location /t {
        content_by_lua_block {
            local radix = require("resty.radixtree")
            local rx = radix.new({
                {
                    paths = "/",
                    metadata = "metadata /",
                },
            })
            ngx.say(rx:isempty())
        }
    }
--- request
GET /t
--- response_body
false
--- no_error_log
[error]



=== TEST 3: isempty on router with path with '*'
--- config
    location /t {
        content_by_lua_block {
            local radix = require("resty.radixtree")
            local rx = radix.new({
                {
                    paths = "/*",
                    metadata = "metadata /",
                },
            })
            ngx.say(rx:isempty())
        }
    }
--- request
GET /t
--- response_body
false
--- no_error_log
[error]