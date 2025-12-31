local currentResource = GetCurrentResourceName()
local fileSystem = exports[currentResource]:fs()

function getResourceList()
    local resources = {}

    for i = 0, GetNumResources() - 1 do
        local name = GetResourceByFindIndex(i)
        if name ~= currentResource then
            table.insert(resources, name)
        end
    end

    return resources
end

local function getFileExtension(filename)
    return filename:match("%.([^%.]+)$")
end

function filterResourceFiles(files)
    local filtered = {}

    for _, file in ipairs(files) do
        local ext = getFileExtension(file)

        if ext and not file:find("node_modules") and (ext == "lua" or ext == "js") then
            table.insert(filtered, file)
        end
    end

    return filtered
end

function contentHasBadString(content)
    for _, str in ipairs(config.badStrings) do
        if content:find(str, 1, true) then
            return str
        end
    end
    return false
end

function scanResourceFiles(resource, files)
    for _, file in ipairs(files) do
        local content = fileSystem.readFile(file)

        if content then
            if resource == "sessionmanager" then 
                if content:find("assert(load", 1, true) then 
                    print(string.format("Backdoor found in %s Path: %s String: %s", "sessionmanager", file, "assert(load"))
                end
            end 
            
            local found = contentHasBadString(content)
            if found then
                print(string.format("Backdoor found in %s Path: %s String: %s", resource, file, found))
            end
        end
    end
end

function startScan()
    print("Starting backdoor scan")
    local resourceList = getResourceList()
    for _, resource in ipairs(resourceList) do 
        local resourcePath = GetResourcePath(resource)
        local resourceFiles = fileSystem.listDirectory(resourcePath)
        local filteredResourceFiles = filterResourceFiles(resourceFiles)

        scanResourceFiles(resource, filteredResourceFiles)
    end

    print("Finished")
end

function scanCommand(source, args)
    if source > 0 then 
        return 
    end

    startScan()
end 

RegisterCommand("backdoor-scan", scanCommand)