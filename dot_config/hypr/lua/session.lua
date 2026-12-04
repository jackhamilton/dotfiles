-- Preserve the historical on-created-empty behavior for the first two workspaces.
hl.on("workspace.created", function(workspace)
    if not workspace.is_empty then return end

    if workspace.id == 1 then
        hl.exec_cmd("librewolf")
    elseif workspace.id == 2 then
        hl.exec_cmd("vesktop --force-renderer-accessibility")
    end
end)
