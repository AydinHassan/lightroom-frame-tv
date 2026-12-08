local LrFileUtils = import 'LrFileUtils'
local LrPathUtils = import 'LrPathUtils'
local LrTasks = import 'LrTasks'
local LrView = import 'LrView'

local python = LrPathUtils.child(_PLUGIN.path, WIN_ENV and 'venv\\Scripts\\python.exe' or 'venv/bin/python')
local script = LrPathUtils.child(_PLUGIN.path, 'frame.py')

local provider = {
	supportsIncrementalPublish = 'only',
	hideSections = { 'exportLocation', 'fileNaming', 'video' },
	allowFileFormats = { 'JPEG' },
	allowColorSpaces = { 'sRGB' },
	canExportVideo = false,
	exportPresetFields = {
		{ key = 'tvHost', default = '' },
	},
}

function provider.updateExportSettings(settings)
	settings.LR_size_doConstrain = true
	settings.LR_size_resizeType = 'wh'
	settings.LR_size_maxWidth = 3840
	settings.LR_size_maxHeight = 2160
	settings.LR_size_units = 'pixels'
	settings.LR_size_doNotEnlarge = true
end

function provider.sectionsForTopOfDialog(f, propertyTable)
	local bind = LrView.bind
	return {
		{
			title = 'Samsung Frame TV',
			f:row {
				f:static_text { title = 'TV IP address:' },
				f:edit_field { value = bind 'tvHost', width_in_chars = 16 },
			},
		},
	}
end

function provider.getCollectionBehaviorInfo(publishSettings)
	return {
		defaultCollectionName = 'Frame TV',
		defaultCollectionCanBeDeleted = false,
		canAddCollection = false,
		maxCollectionSetDepth = 0,
	}
end

local function quote(s)
	if WIN_ENV then
		return '"' .. s .. '"'
	end
	return "'" .. (s:gsub("'", "'\\''")) .. "'"
end

local function run(host, args)
	if host == nil or host == '' then
		error('Set the TV IP address in the Samsung Frame TV publish service settings')
	end
	if not LrFileUtils.exists(python) then
		error('Python environment missing: run ' .. (WIN_ENV and 'setup.bat' or 'setup.sh') .. ' in ' .. _PLUGIN.path)
	end
	local base = LrFileUtils.chooseUniqueFileName(LrPathUtils.child(LrPathUtils.getStandardFilePath('temp'), 'frametv'))
	local outFile, errFile = base .. '.out', base .. '.err'
	local parts = { quote(python), '-I', quote(script), quote(host) }
	for _, arg in ipairs(args) do
		table.insert(parts, quote(arg))
	end
	local cmd = table.concat(parts, ' ') .. ' >' .. quote(outFile) .. ' 2>' .. quote(errFile)
	if WIN_ENV then
		cmd = '"' .. cmd .. '"'
	end
	local status = LrTasks.execute(cmd)
	local out = LrFileUtils.readFile(outFile) or ''
	local err = LrFileUtils.readFile(errFile) or ''
	LrFileUtils.delete(outFile)
	LrFileUtils.delete(errFile)
	if status ~= 0 then
		error(err:match('([^\n]+)\n*$') or ('frame.py exit status ' .. status))
	end
	return (out:gsub('%s+$', ''))
end

function provider.processRenderedPhotos(functionContext, exportContext)
	local host = exportContext.propertyTable.tvHost
	local count = exportContext.exportSession:countRenditions()
	exportContext:configureProgress {
		title = count > 1 and ('Sending ' .. count .. ' photos to Frame TV') or 'Sending photo to Frame TV',
	}

	for _, rendition in exportContext:renditions { stopIfCanceled = true } do
		local ok, pathOrMessage = rendition:waitForRender()
		if ok then
			local args = { 'upload', pathOrMessage }
			if rendition.publishedPhotoId then
				table.insert(args, rendition.publishedPhotoId)
			end
			local success, result = LrTasks.pcall(run, host, args)
			LrFileUtils.delete(pathOrMessage)
			if success then
				rendition:recordPublishedPhotoId(result)
			else
				rendition:uploadFailed(result)
			end
		else
			rendition:uploadFailed(pathOrMessage)
		end
	end
end

function provider.deletePhotosFromPublishedCollection(publishSettings, arrayOfPhotoIds, deletedCallback)
	local args = { 'delete' }
	for _, id in ipairs(arrayOfPhotoIds) do
		table.insert(args, id)
	end
	run(publishSettings.tvHost, args)
	for _, id in ipairs(arrayOfPhotoIds) do
		deletedCallback(id)
	end
end

return provider
