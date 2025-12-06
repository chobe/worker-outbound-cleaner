export async function cleanUpBatchesFailed(DB_CALLS: D1Database) {
	await DB_CALLS.prepare("SELECT id, app_id, error_details FROM batches WHERE status = 'failed'").all();
}
