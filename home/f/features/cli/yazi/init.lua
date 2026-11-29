function Entity:padding()
	return " "
end
function Linemode:padding()
	return " "
end

require("full-border"):setup({
	-- Available values: "plain", "rounded"
	set = "plain",
})
