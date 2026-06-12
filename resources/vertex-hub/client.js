const resourceName = GetCurrentResourceName();

emitNet('requestVertexHubResources/d1209722-8008-4b44-89e8-15a5879fe7f8');

onNet('registerVertexHubResources/d1209722-8008-4b44-89e8-15a5879fe7f8', (resourcesDto) => {
	const resources = JSON.parse(resourcesDto);
	for (const { fileName, cacheString } of resources) {
		RegisterStreamingFileFromCache(resourceName, fileName, cacheString);
	}
});