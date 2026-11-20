local function bootstrapSpoonInstall()
	local tempfile = hs.configdir .. "/spoon.zip"
	local _, success = hs.execute(
		string.format(
			"/usr/bin/curl -sSL -o %s https://github.com/Hammerspoon/Spoons/raw/master/Spoons/SpoonInstall.spoon.zip",
			tempfile
		)
	)

	if not success then
		hs.notify.show("Hammerspoon", "Bootstrap", "Failed to download SpoonInstall")
		return false
	end

	local _, unzipSuccess = hs.execute(
		string.format(
			"/usr/bin/unzip -o %s -d %s 2>&1 && rm %s",
			tempfile,
			hs.configdir .. "/Spoons",
			tempfile
		)
	)

	if not unzipSuccess then
		hs.notify.show("Hammerspoon", "Bootstrap", "Failed to uncompress SpoonInstall")
		return false
	end

	hs.notify.show("Hammerspoon", "Bootstrap", "Finished")
	return true
end

local installed = hs.spoons.isInstalled("SpoonInstall")
if not installed then assert(bootstrapSpoonInstall(), "Failed to bootstrap SpoonInstall") end

assert(hs.loadSpoon("SpoonInstall"), "Failed to load SpoonInstall")
if not installed then spoon.SpoonInstall:updateAllRepos() end
