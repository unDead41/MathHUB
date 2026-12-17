import assert from 'node:assert/strict'
import {readFile} from 'node:fs/promises'
import {PGlite} from '@electric-sql/pglite'
const db = new PGlite()
try {
  const ddl = await readFile(new URL('../supabase/migrations/20261216212845_mathhub_luna_limits.sql',import.meta.url),'utf8')
  await db.exec('create role anon;create role authenticated;create role service_role bypassrls;' + ddl)
  async function reserve(n) {
    return (await db.query('select public.mathhub_reserve_luna($1) ok',[n])).rows[0].ok
  }
  for (const role of ['anon','authenticated']) {
    await db.exec('set role '+role)
    await assert.rejects(reserve(40),/permission denied/)
    await assert.rejects(db.query('select * from public.mathhub_luna_budget'),/permission denied/)
    await db.exec('reset role')
  }
  await db.exec('set role service_role')
  assert.equal(await reserve(0),false)
  assert.equal(await reserve(501),false)
  assert.equal((await Promise.all(Array.from({length:10},()=>reserve(3)))).filter(Boolean).length,3)
  for(let i=0;i<5;i++) assert.equal(await reserve(40),true)
  assert.equal(await reserve(40),false)
  await db.exec("update public.mathhub_luna_budget set minute_utc=minute_utc-interval '1 minute'")
  assert.equal(await reserve(8),false)
  assert.equal(await reserve(9),true)
  await db.exec("update public.mathhub_luna_budget set day_utc=day_utc-1,minute_utc=minute_utc-interval '1 day'")
  assert.equal(await reserve(1),true)
  console.log('PASS restricted roles, burst, project budget, disabled, expiry')
} finally { await db.close() }
