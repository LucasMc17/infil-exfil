@tool
## Resource representing a specific type of tile in the [NavigableGridMap], and specifically listing its potential connections to neighboring tiles as [TileConnection] resources.
class_name Tile
extends Resource 

enum MapTile {
	FLOOR,
	WALL,
	CORNER,
	PASSAGE,
	DEAD_END
}

## The name of the tile type.
@export var name : String
## Boolean representing whether or not the tile is navigable.
@export var navigable := true
## Whether or not the relative positions of possible connections should account for the rotation of the specific tile instance.
@export var should_respect_rotation := true
## Array of potential connections for this tile.
@export var viable_neighbors : Array[TileConnection] = []
## The directions on which a debug wall should be automatically added for this tile during the BuildDebugWalls editor script.
@export_flags("Front", "Back", "Right", "Left", "Floor") var walled_sides : int = 16
## The map tile that this space should be represented with on the map scene.
@export var map_tile : MapTile
## The icon, if any, to be shown on the map at this tile's position.
@export var map_icon : Texture2D

## Returns a dictionary of relative positions to which this tile should connect.
func get_viable_connections(position : Vector3i, basis : Basis) -> Dictionary[Vector3i, bool]:
	var result : Dictionary[Vector3i, bool] = {}
	if navigable:
		for neighbor : TileConnection in viable_neighbors:
			var to_add = neighbor.relative_position
			if should_respect_rotation:
				to_add = Vector3i(Vector3(to_add) * basis)
			result[position + to_add] = neighbor.must_be_two_way
	
	return result


## Returns an array of vector3is representing the positions of tiles this tile is tenuously connected to. These connections can be broken under certain circumstances.
func get_unstable_connections(position : Vector3i, basis : Basis) -> Array[Vector3i]:
	var result : Array[Vector3i]
	if navigable:
		for neighbor : TileConnection in viable_neighbors:
			if !neighbor.is_stable:
				result.append(position + Vector3i(Vector3(neighbor.relative_position) * basis))
	
	return result
