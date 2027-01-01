extends SceneTree
# Save the 512px mip chains as a portable fallback for source checkouts.
func _initialize():
 for layer in 9:
  for kind in ["color","relief"]:
   var name="res://terrain/%d-%s"%[layer,kind]
   var file=FileAccess.open(name+".bank",FileAccess.READ)
   if not file:
    push_error("Build the full material pack first using sh tools/bake.sh")
    quit(1)
    return
   file.seek(4*(4096*4096+2048*2048+1024*1024))
   var out=FileAccess.open(name+".tile",FileAccess.WRITE)
   out.store_buffer(file.get_buffer(file.get_length()-file.get_position()))
   out.close()
 quit()
