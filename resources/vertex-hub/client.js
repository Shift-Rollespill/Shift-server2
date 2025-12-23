const resourceName = GetCurrentResourceName();

emitNet('requestVertexHubResources/22c5e3dd-ff6c-4709-b37b-c311b8964ca1');

onNet('registerVertexHubResources/22c5e3dd-ff6c-4709-b37b-c311b8964ca1', (resourcesDto) => {
	const resources = JSON.parse(resourcesDto);
	for (const { fileName, cacheString } of resources) {
		RegisterStreamingFileFromCache(resourceName, fileName, cacheString);
	}
});