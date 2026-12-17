import { handler } from './luna.mjs'

Deno.serve(handler((name: string) => Deno.env.get(name), fetch))
