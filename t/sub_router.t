# vim:set ft= ts=4 sw=4 et fdm=marker:

use t::RX 'no_plan';

repeat_each(1);
run_tests();

__DATA__

=== TEST 1: get_sub_router on exact path match with sub_router
--- config
    location /t {
        content_by_lua_block {
            local radix = require("resty.radixtree")
            local router_opts = {
                no_param_match = true
            }
            local rx = radix.new({
                {
                    id = "1",
                    paths = string.reverse("example-1.com"),
                    sub_router = { name = "sub_router 1" },
                    metadata = "metadata 1",
                },
                {
                    id = "2",
                    paths = string.reverse("example-1.com"),
                    sub_router = { name = "sub_router 2" },
                    metadata = "metadata 2",
                },
                {
                    id = "3",
                    paths = string.reverse("example-2.com"),
                    sub_router = { name = "sub_router 3" },
                    metadata = "metadata 3",
                }
            })


            -- step 1. get existing subrouter with id = '1'
            ngx.say(rx:get_sub_router("1", string.reverse("example-1.com"), router_opts).name)

            -- step 2. get existing subrouter with id = '2'
            ngx.say(rx:get_sub_router("2", string.reverse("example-1.com"), router_opts).name)

            -- step 3. get existing subrouter with id = '3'
            ngx.say(rx:get_sub_router("3", string.reverse("example-2.com"), router_opts).name)

            -- step 4. get subrouter with not existing 'id', but existing path
            ngx.say(rx:get_sub_router("5", string.reverse("example-1.com"), router_opts))

            -- step 5. get subrouter with not existing 'path'
            ngx.say(rx:get_sub_router("1", string.reverse("example-10.com"), router_opts))
        }
    }
--- request
GET /t
--- response_body
sub_router 1
sub_router 2
sub_router 3
nil
nil
--- no_error_log
[error]



=== TEST 2: get_sub_router on '*' path match with sub_router
--- config
    location /t {
        content_by_lua_block {
            local radix = require("resty.radixtree")
            local router_opts = {
                no_param_match = true
            }
            local rx = radix.new({
                {
                    id = "1",
                    paths = string.reverse("*.example.com"),
                    sub_router = { name = "sub_router 1" },
                    metadata = "metadata 1",
                },
                {
                    id = "2",
                    paths = string.reverse("test.example.com"),
                    sub_router = { name = "sub_router 2" },
                    metadata = "metadata 2",
                },
            })

            -- step 1. get existing subrouter with id = '1'
            ngx.say(rx:get_sub_router("1", string.reverse("*.example.com"), router_opts).name)
            -- step 2. get existing subrouter with id = '2'
            ngx.say(rx:get_sub_router("2", string.reverse("test.example.com"), router_opts).name)
            -- step 3. get subrouter with not existing 'id', but existing path
            ngx.say(rx:get_sub_router("3", string.reverse("*.example.com"), router_opts))
            -- step 4. get subrouter with not existing 'path'
            ngx.say(rx:get_sub_router("1", string.reverse("*.example-1.com"), router_opts))
        }
    }
--- request
GET /t
--- response_body
sub_router 1
sub_router 2
nil
nil
--- no_error_log
[error]


