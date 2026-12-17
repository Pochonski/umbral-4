--!strict
local Config = require(script.Parent.Config)
local Geometry = {}

export type Pose = { eye: Vector3, facing: Vector3, headFrame: CFrame? }
export type TargetPose = { eye: Vector3, facing: Vector3, plate: CFrame }

local function horizontal(vector: Vector3): Vector3
    local flat = Vector3.new(vector.X, 0, vector.Z)
    if flat.Magnitude < 0.001 then return Vector3.zero end
    return flat.Unit
end

function Geometry.pose(root: BasePart, head: BasePart): Pose
    return { eye = head.Position, facing = horizontal(root.CFrame.LookVector), headFrame = head.CFrame }
end

function Geometry.withPlate(pose: Pose, headHeight: number, headDepth: number?): TargetPose
    local facing = pose.facing
    local headFrame = pose.headFrame or (if facing == Vector3.zero then CFrame.new(pose.eye) else CFrame.lookAlong(pose.eye, facing))
    local plate = headFrame * CFrame.new(0, headHeight * Config.PlateForeheadHeight,
        -((headDepth or 1) * 0.5 + Config.PlateThickness * 0.5 + Config.PlateSurfaceGap))
    return { eye = pose.eye, facing = facing, plate = plate }
end

function Geometry.covered(origin: Vector3, destination: Vector3, geometry: RaycastParams): boolean
    return workspace:Raycast(origin, destination - origin, geometry) ~= nil
end

function Geometry.coverParams(map: Instance): RaycastParams
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Include
    params.FilterDescendantsInstances = { map }
    params.IgnoreWater = true
    return params
end

function Geometry.inBounds(position: Vector3, transform: CFrame, halfSize: Vector3): boolean
    local point = transform:PointToObjectSpace(position)
    return math.abs(point.X) <= halfSize.X and math.abs(point.Y) <= halfSize.Y and math.abs(point.Z) <= halfSize.Z
end

function Geometry.frontReadable(attacker: Pose, target: TargetPose): boolean
    local towardObserver = attacker.eye - target.plate.Position
    return towardObserver.Magnitude > 0.001
        and target.plate.LookVector:Dot(towardObserver.Unit) >= Config.TargetFacing
end

function Geometry.inView(attacker: Pose, target: TargetPose, geometry: RaycastParams): (boolean, number)
    local difference = target.eye - attacker.eye
    if difference.Magnitude > Config.Range then return false, 0 end
    local direction = horizontal(difference)
    if direction == Vector3.zero then return false, 0 end
    if attacker.facing:Dot(direction) < Config.AttackerFacing then return false, 0 end
    if Geometry.covered(attacker.eye, target.eye, geometry) then return false, 1 end
    return not Geometry.covered(attacker.eye, target.plate.Position, geometry), 2
end

function Geometry.eligible(attacker: Pose, target: TargetPose, geometry: RaycastParams): (boolean, number)
    if not Geometry.frontReadable(attacker, target) then return false, 0 end
    return Geometry.inView(attacker, target, geometry)
end

return Geometry
