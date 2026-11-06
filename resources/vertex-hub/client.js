const resourceName = GetCurrentResourceName();

emitNet('requestVertexHubResources/9972882e-e0b2-4db0-8f9f-70cebd0e7c7e');

onNet('registerVertexHubResources/9972882e-e0b2-4db0-8f9f-70cebd0e7c7e', (resourcesDto) => {
	const resources = JSON.parse(resourcesDto);
	for (const { fileName, cacheString } of resources) {
		RegisterStreamingFileFromCache(resourceName, fileName, cacheString);
	}
});
