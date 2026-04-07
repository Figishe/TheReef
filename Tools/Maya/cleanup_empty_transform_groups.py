import maya.cmds as cmds

def delete_empty_transforms():
    deleted_any = True
    
    while deleted_any:
        deleted_any = False
        transforms = cmds.ls(type='transform')

        for t in transforms:
            if t in ['persp', 'top', 'front', 'side']:
                continue

            shapes = cmds.listRelatives(t, shapes=True)
            children = cmds.listRelatives(t, children=True)
            
            if not shapes and not children:
                try:
                    cmds.delete(t)
                    deleted_any = True
                except:
                    pass

    print("Cleanup complete")

delete_empty_transforms()