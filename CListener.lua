local listener = {}

function listener.Listen(instance, validator)
  local result = {}
  result.LastValid = nil
  result.Captures = {}
  result.OnCaptureCallbacks = {}
  result.OnFinishCallbacks = {}
  result.Finished = false
  local c = instance.ChildAdded:Connect(function(child)
    local valid = validator(child)
    if not valid then return end
    result.LastValid = child
    table.insert(result.Captures, child)
    for _, callback in ipairs(result.OnCaptureCallbacks) do
      callback(child)
    end
    child.Destroying:Connect(function()
      local index = table.find(result.Captures, child)
      if index then table.remove(result.Captures, index) end
      if result.LastValid == child then result.LastValid = nil end
    end)
  end)
  function result:Finish()
    if result.Finished then return end
    for _, callback in ipairs(result.OnFinishCallbacks) do
      callback()
    end
    c:Disconnect()
    table.clear(result.Captures)
    table.clear(result.OnFinishCallbacks)
    table.clear(result.OnCaptureCallbacks)
    result.Finished = true
  end
  function result:OnFinish(callback)
    table.insert(result.OnFinishCallbacks, callback)
  end
  function result:OnCapture(callback)
    table.insert(result.OnCaptureCallbacks, callback)
  end
  function result:WaitForNextCapture()
    local current = result.LastValid
    while current == result.LastValid and not result.Finished do
      task.wait()
    end
    return result.LastValid
  end
  function result:Pop()
    while not result.LastValid and not result.Finished do task.wait() end
    result:Finish()
    return result.LastValid
  end
  return result
end

return listener
