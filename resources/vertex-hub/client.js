const resourceName = GetCurrentResourceName();

emitNet('requestVertexHubResources/db627bfa-5138-4833-a187-9cc6fe2655f2');

onNet('registerVertexHubResources/db627bfa-5138-4833-a187-9cc6fe2655f2', (resourcesDto) => {
	const resources = JSON.parse(resourcesDto);
	for (const { fileName, cacheString } of resources) {
		RegisterStreamingFileFromCache(resourceName, fileName, cacheString);
	}
});