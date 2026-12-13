local assets_begin =
{
    Asset("ANIM", "anim/kq_burst_begin.zip"),
}

local assets_chop =
{
    Asset("ANIM", "anim/kq_burst_chop.zip"),
}

-- 通用创建函数
local function fn(assetname, animsequence)
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddPhysics()
    inst.entity:AddNetwork()
    inst.entity:AddFollower()

    inst.Transform:SetNoFaced()
    inst.Transform:SetScale(1, 1, 1)
    inst.AnimState:SetBank(assetname)
    inst.AnimState:SetBuild(assetname)
    
    -- 播放动画序列
    inst.AnimState:PlayAnimation(animsequence[1])
    -- 依次添加后续动画
    for i = 2, #animsequence do
        inst.AnimState:PushAnimation(animsequence[i], false)
    end

    inst:AddTag("FX")

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    -- 记录最后一个动画的名称
    local last_anim = animsequence[#animsequence]
    -- 增加动画计数，确保所有动画都播放
    local anim_count = 0

    inst:ListenForEvent("animover", function(inst)
        anim_count = anim_count + 1
        -- 当计数等于总动画数时才删除实体
        if anim_count == #animsequence then
            inst:Remove()
        end
    end)

    return inst
end

-- 为不同Prefab定义不同的动画序列
return Prefab("kq_burst_begin", 
    function() return fn("kq_burst_begin", {"idle"}) end,
    assets_begin),

       Prefab("kq_burst_chop", 
    function() return fn("kq_burst_chop", {"idle_1", "idle_2", "idle_3", "empty", "end"}) end, 
    assets_chop)