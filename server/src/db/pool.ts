import 'dotenv/config';
import pg from 'pg';

const { Pool } = pg;
type QueryResultRow = pg.QueryResultRow;

export const pool = process.env.DATABASE_URL
  ? new Pool({
  connectionString: process.env.DATABASE_URL
})
 : new Pool();

export async function query<T extends QueryResultRow = QueryResultRow>(text: string, params: unknown[] = []) {
  const result = await pool.query<T>(text, params);
  return result;
}
