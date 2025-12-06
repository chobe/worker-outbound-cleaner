export async function cleanUpCallsFailed(DB_CALLS: D1Database) {
	await DB_CALLS.prepare("SELECT * FROM calls WHERE status = 'failed'").all();
}
