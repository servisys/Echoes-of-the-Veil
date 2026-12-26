// The service as an Azure Function. It reaches Cosmos DB with the identity of
// the Function App, so there is no key to keep. See README.md.
import { app } from '@azure/functions'
import { CosmosClient } from '@azure/cosmos'
import { ManagedIdentityCredential } from '@azure/identity'
import service from './service.mjs'
import { cosmosStore } from './store-cosmos.mjs'

let store
const open = () => store ??= cosmosStore(new CosmosClient({ endpoint: process.env.COSMOS_ENDPOINT, aadCredentials: new ManagedIdentityCredential() })
	.database(process.env.COSMOS_DATABASE || 'veil').container(process.env.COSMOS_CONTAINER || 'accounts'))

export const answer = async (request, context, more = {}) => {
	const { SITE } = process.env
	// What Azure says about the address may be that of an inner machine.
	if (!/^https:\/\/[^/]+$/.test(SITE || '')) throw Error('SITE must be the public https address, without a final slash')
	const reply = await service.fetch(request, { ...process.env, store: more.store || open(), log: line => context.error(line), ...more })
	return { status: reply.status, headers: Object.fromEntries(reply.headers), body: await reply.text() || undefined }
}

app.http('accounts', { methods: ['GET', 'POST', 'OPTIONS'], authLevel: 'anonymous', route: '{*path}', handler: (request, context) => answer(request, context) })
