--============================================================
--              CART3R OBSIDIAN CRIMSON
--               V8 RESILIENT FIXED EDITION
--============================================================

--============================================================
-- SHARED CONTEXT
--============================================================

local CTX = {
    Failed = false,
    Unloaded = false,
}

--============================================================
-- MODULE RUNNER
--============================================================

local function CART3R_Module(Name, Callback)

    if CTX.Failed then
        return false
    end

    local Success, ErrorMessage =
        xpcall(
            Callback,
            debug.traceback
        )

    if not Success then

        CTX.Failed = true

        warn(
            "\n====================================\n"
            ..
            "[CART3R MODULE ERROR] "
            ..
            tostring(Name)
            ..
            "\n"
            ..
            tostring(ErrorMessage)
            ..
            "\n===================================="
        )

        return false
    end

    return true
end

--============================================================
-- CORE SERVICES
--============================================================

CART3R_Module(
    "CORE SERVICES",

    function()

        CTX.Players =
            game:GetService(
                "Players"
            )

        CTX.UserInputService =
            game:GetService(
                "UserInputService"
            )

        CTX.TeleportService =
            game:GetService(
                "TeleportService"
            )

        CTX.Lighting =
            game:GetService(
                "Lighting"
            )

        CTX.MarketplaceService =
            game:GetService(
                "MarketplaceService"
            )

        CTX.TweenService =
            game:GetService(
                "TweenService"
            )

        CTX.HttpService =
            game:GetService(
                "HttpService"
            )

        CTX.SoundService =
            game:GetService(
                "SoundService"
            )

        CTX.RunService =
            game:GetService(
                "RunService"
            )

        --------------------------------------------------------
        -- V8
        -- 用于检测 Sound 是否真正加载完成
        --------------------------------------------------------


        CTX.LocalPlayer =
            CTX.Players.LocalPlayer

        if not CTX.LocalPlayer then

            error(
                "Players.LocalPlayer unavailable"
            )
        end

        CTX.SessionStartedAt =
            os.clock()

        CTX.MusicRandom =
            Random.new()

        CTX.IsMobile =
            CTX.UserInputService.TouchEnabled
            and
            not CTX.UserInputService.KeyboardEnabled

        print(
            "[CART3R] Core services ready"
        )
    end
)

--============================================================
-- OBSIDIAN LOADER
--============================================================

CART3R_Module(
    "OBSIDIAN",

    function()

        local Repository =
            "https://raw.githubusercontent.com/deividcomsono/Obsidian/main/"

        CTX.ObsidianRepository =
            Repository

        local SourceSuccess,
            Source =
            pcall(
                function()

                    return game:HttpGet(
                        Repository
                        ..
                        "Library.lua",
                        true
                    )

                end
            )

        if
            not SourceSuccess
            or
            type(Source) ~= "string"
            or
            Source == ""
        then

            error(
                "Obsidian Library.lua 下载失败: "
                ..
                tostring(Source)
            )
        end

        local Loader,
            CompileError =
            loadstring(
                Source
            )

        if
            type(Loader)
            ~= "function"
        then

            error(
                "Obsidian 编译失败: "
                ..
                tostring(CompileError)
            )
        end

        local LibrarySuccess,
            Library =
            pcall(
                Loader
            )

        if
            not LibrarySuccess
            or
            type(Library)
            ~= "table"
        then

            error(
                "Obsidian 初始化失败: "
                ..
                tostring(Library)
            )
        end

        CTX.Library =
            Library

        print(
            "[CART3R] Obsidian ready"
        )
    end
)

--============================================================
-- THEME + ASSETS
--============================================================

CART3R_Module(
    "THEME AND ASSETS",

    function()

        local Library =
            CTX.Library

        --------------------------------------------------------
        -- COLORS
        --------------------------------------------------------

        CTX.C = {

            Background =
                Color3.fromRGB(
                    7,
                    5,
                    6
                ),

            Main =
                Color3.fromRGB(
                    16,
                    7,
                    10
                ),

            Accent =
                Color3.fromRGB(
                    177,
                    22,
                    43
                ),

            AccentBright =
                Color3.fromRGB(
                    231,
                    42,
                    66
                ),

            Outline =
                Color3.fromRGB(
                    71,
                    20,
                    29
                ),

            Font =
                Color3.fromRGB(
                    244,
                    234,
                    237
                ),

            Dark =
                Color3.fromRGB(
                    3,
                    2,
                    3
                ),

            White =
                Color3.fromRGB(
                    255,
                    245,
                    247
                ),

            Red =
                Color3.fromRGB(
                    239,
                    46,
                    65
                ),
        }

        local C =
            CTX.C

        --------------------------------------------------------
        -- ASSETS
        --------------------------------------------------------

        CTX.BACKGROUND_IMAGE_URL =
            "https://github.com/sjskxkxdn/tupian/releases/download/tupian/Screenshot_2026_1016_192405.png"

        CTX.BACKGROUND_FOLDER =
            "CART3R"

        CTX.BACKGROUND_FILE =
            "CART3R/background.png"

        CTX.CART3R_MAIN_LOGO_URL =
            "https://img.icons8.com/ios-filled/96/C81D3D/skull.png"

        CTX.CART3R_MINI_LOGO_URL =
            "https://img.icons8.com/ios-filled/96/E72A42/fire-element.png"

        --------------------------------------------------------
        -- ENSURE FOLDER
        --------------------------------------------------------

        local function EnsureFolder(Folder)

            if
                type(makefolder) ~= "function"
                or
                type(isfolder) ~= "function"
            then

                return false
            end

            if not isfolder(Folder) then

                pcall(
                    function()

                        makefolder(
                            Folder
                        )

                    end
                )
            end

            return isfolder(Folder)
        end

        CTX.EnsureFolder =
            EnsureFolder

        EnsureFolder(
            "CART3R"
        )

        --------------------------------------------------------
        -- DOWNLOAD ASSET
        --------------------------------------------------------

        local function DownloadAsset(URL, FilePath)

    local GetAsset = nil

    if type(getcustomasset) == "function" then
        GetAsset = getcustomasset
    elseif type(getsynasset) == "function" then
        GetAsset = getsynasset
    end

    if
        type(writefile) ~= "function"
        or type(isfile) ~= "function"
        or not GetAsset
    then
        return nil
    end

    local function IsValidImage(Data)

        if type(Data) ~= "string" or #Data < 100 then
            return false
        end

        -- PNG
        if string.sub(Data, 1, 8) == "\137PNG\13\10\26\10" then
            return true
        end

        -- JPG
        if
            string.byte(Data, 1) == 255
            and string.byte(Data, 2) == 216
        then
            return true
        end

        -- WEBP
        if
            string.sub(Data, 1, 4) == "RIFF"
            and string.sub(Data, 9, 12) == "WEBP"
        then
            return true
        end

        return false
    end

    ------------------------------------------------
    -- 检查原来的背景缓存
    ------------------------------------------------

    if isfile(FilePath) and type(delfile) == "function" then
    pcall(function()
        delfile(FilePath)
    end)
end

    ------------------------------------------------
    -- REAL / PC 下载
    ------------------------------------------------

    local Data = nil

    local RequestFunction = nil

    if type(request) == "function" then
        RequestFunction = request

    elseif type(http_request) == "function" then
        RequestFunction = http_request

    elseif
        type(http) == "table"
        and type(http.request) == "function"
    then
        RequestFunction = http.request
    end

    if RequestFunction then

        local OK, Response =
            pcall(
                function()

                    return RequestFunction({
                        Url = URL,
                        Method = "GET",

                        Headers = {
                            ["User-Agent"] =
                                "Mozilla/5.0",

                            ["Accept"] =
                                "image/*,*/*;q=0.8",
                        },
                    })

                end
            )

        if
            OK
            and type(Response) == "table"
        then

            local Body =
                Response.Body
                or Response.body

            local Success =
                Response.Success

            if Success == nil then

                local Code =
                    tonumber(
                        Response.StatusCode
                        or Response.Status
                        or Response.status_code
                    )

                Success =
                    Code
                    and Code >= 200
                    and Code < 300
            end

            if
                Success
                and IsValidImage(Body)
            then
                Data = Body
            end
        end
    end

    ------------------------------------------------
    -- request 不行就回退 HttpGet
    ------------------------------------------------

    if not Data then

        local OK, Result =
            pcall(
                function()
                    return game:HttpGet(
                        URL,
                        true
                    )
                end
            )

        if
            OK
            and IsValidImage(Result)
        then
            Data = Result
        end
    end

    if not Data then

        warn(
            "[CART3R] 背景图片下载失败: "
            .. tostring(URL)
        )

        return nil
    end

    ------------------------------------------------
    -- 写入图片
    ------------------------------------------------

    local WriteOK =
        pcall(
            function()
                writefile(
                    FilePath,
                    Data
                )
            end
        )

    if not WriteOK then
        return nil
    end

    ------------------------------------------------
    -- 转成本地资源
    ------------------------------------------------

    local AssetOK, Asset =
        pcall(
            function()
                return GetAsset(
                    FilePath
                )
            end
        )

    if
        AssetOK
        and type(Asset) == "string"
        and Asset ~= ""
    then
        return Asset
    end

    return nil
end

        --------------------------------------------------------
        -- BACKGROUND
        --------------------------------------------------------

        local BackgroundAsset =
            DownloadAsset(
                CTX.BACKGROUND_IMAGE_URL,
                CTX.BACKGROUND_FILE
            )

        CTX.BACKGROUND_ASSET =
            BackgroundAsset

        CTX.ACTIVE_BACKGROUND =
            BackgroundAsset

        --------------------------------------------------------
        -- LOGO
        --------------------------------------------------------

        CTX.CART3R_MAIN_LOGO =
            DownloadAsset(
                CTX.CART3R_MAIN_LOGO_URL,
                "CART3R/main_logo.png"
            )
            or
            "diamond"

        CTX.CART3R_MINI_LOGO =
            DownloadAsset(
                CTX.CART3R_MINI_LOGO_URL,
                "CART3R/mini_logo.png"
            )
            or
            "flame"

        --------------------------------------------------------
        -- OBSIDIAN THEME
        --------------------------------------------------------

        Library.IsLightTheme =
            false

        Library.ForceCheckbox =
            false

        Library.ShowToggleFrameInKeybinds =
            true

        Library.ShowCustomCursor =
            false

        Library.Scheme.BackgroundColor =
            C.Background

        Library.Scheme.MainColor =
            C.Main

        Library.Scheme.AccentColor =
            C.Accent

        Library.Scheme.OutlineColor =
            C.Outline

        Library.Scheme.FontColor =
            C.Font

        Library.Scheme.RedColor =
            C.Red

        Library.Scheme.DestructiveColor =
            C.Red

        Library.Scheme.DarkColor =
            C.Dark

        Library.Scheme.WhiteColor =
            C.White

        Library.Scheme.BackgroundImage =
            CTX.ACTIVE_BACKGROUND

        print(
            "[CART3R] Theme ready"
        )
    end
)

--============================================================
-- COMMON HELPERS
--============================================================

CART3R_Module(
    "COMMON HELPERS",

    function()

        CTX.FormatRuntime =
            function(Seconds)

                Seconds =
                    math.max(
                        0,
                        math.floor(
                            tonumber(
                                Seconds
                            )
                            or
                            0
                        )
                    )

                local Hours =
                    math.floor(
                        Seconds / 3600
                    )

                local Minutes =
                    math.floor(
                        (
                            Seconds % 3600
                        )
                        /
                        60
                    )

                local Secs =
                    Seconds % 60

                return string.format(
                    "%02d:%02d:%02d",
                    Hours,
                    Minutes,
                    Secs
                )
            end

        --------------------------------------------------------
        -- NOTIFY
        --------------------------------------------------------

        CTX.Notify =
            function(
                Title,
                Description,
                Icon,
                Time
            )

                pcall(
                    function()

                        CTX.Library:Notify({

                            Title =
                                Title
                                or
                                "CART3R",

                            Description =
                                Description
                                or
                                "",

                            Time =
                                Time
                                or
                                2.5,

                            Icon =
                                Icon
                                or
                                "info",

                            IconColor =
                                CTX.C.AccentBright,
                        })

                    end
                )
            end

        --------------------------------------------------------
        -- HEADSHOT
        --------------------------------------------------------

        CTX.PlayerHeadshot =
            (
                "rbxthumb://type=AvatarHeadShot&id=%d&w=420&h=420"
            ):format(
                CTX.LocalPlayer.UserId
            )

        pcall(
            function()

                local Content,
                    Ready =
                    CTX.Players:
                        GetUserThumbnailAsync(
                            CTX.LocalPlayer.UserId,
                            Enum.ThumbnailType.HeadShot,
                            Enum.ThumbnailSize.Size420x420
                        )

                if
                    Ready
                    and
                    type(Content) == "string"
                    and
                    Content ~= ""
                then

                    CTX.PlayerHeadshot =
                        Content
                end
            end
        )

        --------------------------------------------------------
        -- GAME ICON
        --------------------------------------------------------

        CTX.GameIcon =
            (
                "rbxthumb://type=GameIcon&id=%d&w=150&h=150"
            ):format(
                game.GameId
            )

        CTX.GameName =
            "当前游戏"

        pcall(
            function()

                local Info =
                    CTX.MarketplaceService:
                        GetProductInfoAsync(
                            game.PlaceId,
                            Enum.InfoType.Asset
                        )

                if
                    Info
                    and
                    type(Info.Name)
                    ==
                    "string"
                    and
                    Info.Name
                    ~= ""
                then

                    CTX.GameName =
                        Info.Name
                end
            end
        )

        print(
            "[CART3R] Common helpers ready"
        )
    end
)

--============================================================
-- CART3R CRIMSON CINEMATIC BOOT LOADING
--============================================================

CART3R_Module(
    "BOOT LOADING",

    function()

        --------------------------------------------------------
        -- SERVICES
        --------------------------------------------------------

        local TweenService =
            CTX.TweenService

        local RunService =
            CTX.RunService

        local PlayerGui =
            CTX.LocalPlayer:
                WaitForChild(
                    "PlayerGui"
                )


        --------------------------------------------------------
        -- 清理旧加载层
        --------------------------------------------------------

        local Old =
            PlayerGui:
                FindFirstChild(
                    "CART3R_CRIMSON_BOOT"
                )

        if Old then
            Old:
                Destroy()
        end


        --------------------------------------------------------
        -- SCREEN GUI
        --------------------------------------------------------

        local BootGui =
            Instance.new(
                "ScreenGui"
            )

        BootGui.Name =
            "CART3R_CRIMSON_BOOT"

        BootGui.IgnoreGuiInset =
            true

        BootGui.ResetOnSpawn =
            false

        BootGui.DisplayOrder =
            9999999

        BootGui.ZIndexBehavior =
            Enum.ZIndexBehavior.Sibling

        BootGui.Parent =
            PlayerGui


        --------------------------------------------------------
        -- 主黑色背景
        --------------------------------------------------------

        local Background =
            Instance.new(
                "Frame"
            )

        Background.Name =
            "Background"

        Background.Size =
            UDim2.fromScale(
                1,
                1
            )

        Background.BackgroundColor3 =
            Color3.fromRGB(
                3,
                3,
                5
            )

        Background.BorderSizePixel =
            0

        Background.BackgroundTransparency =
            0

        Background.ZIndex =
            1

        Background.Parent =
            BootGui


        --------------------------------------------------------
        -- 暗红色背景呼吸
        --------------------------------------------------------

        local CrimsonAura =
            Instance.new(
                "Frame"
            )

        CrimsonAura.AnchorPoint =
            Vector2.new(
                0.5,
                0.5
            )

        CrimsonAura.Position =
            UDim2.fromScale(
                0.5,
                0.55
            )

        CrimsonAura.Size =
            UDim2.fromScale(
                1.35,
                1.15
            )

        CrimsonAura.BorderSizePixel =
            0

        CrimsonAura.BackgroundColor3 =
            Color3.fromRGB(
                130,
                0,
                18
            )

        CrimsonAura.BackgroundTransparency =
            0.82

        CrimsonAura.ZIndex =
            2

        CrimsonAura.Parent =
            Background


        local AuraGradient =
            Instance.new(
                "UIGradient"
            )

        AuraGradient.Rotation =
            90

        AuraGradient.Transparency =
            NumberSequence.new({

                NumberSequenceKeypoint.new(
                    0,
                    1
                ),

                NumberSequenceKeypoint.new(
                    0.45,
                    0.72
                ),

                NumberSequenceKeypoint.new(
                    0.68,
                    0.86
                ),

                NumberSequenceKeypoint.new(
                    1,
                    1
                ),

            })

        AuraGradient.Parent =
            CrimsonAura


        --------------------------------------------------------
        -- 环境暗纹
        --------------------------------------------------------

        local Vignette =
            Instance.new(
                "Frame"
            )

        Vignette.Size =
            UDim2.fromScale(
                1,
                1
            )

        Vignette.BackgroundColor3 =
            Color3.fromRGB(
                0,
                0,
                0
            )

        Vignette.BackgroundTransparency =
            0.35

        Vignette.BorderSizePixel =
            0

        Vignette.ZIndex =
            3

        Vignette.Parent =
            Background


        local VignetteGradient =
            Instance.new(
                "UIGradient"
            )

        VignetteGradient.Rotation =
            90

        VignetteGradient.Transparency =
            NumberSequence.new({

                NumberSequenceKeypoint.new(
                    0,
                    0.15
                ),

                NumberSequenceKeypoint.new(
                    0.45,
                    0.85
                ),

                NumberSequenceKeypoint.new(
                    1,
                    0.08
                ),

            })

        VignetteGradient.Parent =
            Vignette


        --------------------------------------------------------
        -- 中央容器
        --------------------------------------------------------

        local Center =
            Instance.new(
                "Frame"
            )

        Center.Name =
            "Center"

        Center.AnchorPoint =
            Vector2.new(
                0.5,
                0.5
            )

        Center.Position =
            UDim2.fromScale(
                0.5,
                0.48
            )

        Center.Size =
            UDim2.fromOffset(
                CTX.IsMobile
                    and 330
                    or 440,

                CTX.IsMobile
                    and 300
                    or 340
            )

        Center.BackgroundTransparency =
            1

        Center.ZIndex =
            20

        Center.Parent =
            Background


        --------------------------------------------------------
        -- 整体启动缩放
        --------------------------------------------------------

        local CenterScale =
            Instance.new(
                "UIScale"
            )

        CenterScale.Scale =
            0.72

        CenterScale.Parent =
            Center


        --------------------------------------------------------
        -- 外部能量环
        --------------------------------------------------------

        local OuterRing =
            Instance.new(
                "Frame"
            )

        OuterRing.Name =
            "OuterRing"

        OuterRing.AnchorPoint =
            Vector2.new(
                0.5,
                0.5
            )

        OuterRing.Position =
            UDim2.fromScale(
                0.5,
                0.33
            )

        OuterRing.Size =
            UDim2.fromOffset(
                128,
                128
            )

        OuterRing.BackgroundTransparency =
            1

        OuterRing.ZIndex =
            22

        OuterRing.Parent =
            Center


        local OuterCorner =
            Instance.new(
                "UICorner"
            )

        OuterCorner.CornerRadius =
            UDim.new(
                1,
                0
            )

        OuterCorner.Parent =
            OuterRing


        local OuterStroke =
            Instance.new(
                "UIStroke"
            )

        OuterStroke.Color =
            Color3.fromRGB(
                255,
                20,
                48
            )

        OuterStroke.Thickness =
            2.2

        OuterStroke.Transparency =
            0.15

        OuterStroke.Parent =
            OuterRing


        local OuterGradient =
            Instance.new(
                "UIGradient"
            )

        OuterGradient.Color =
            ColorSequence.new({

                ColorSequenceKeypoint.new(
                    0,
                    Color3.fromRGB(
                        255,
                        0,
                        30
                    )
                ),

                ColorSequenceKeypoint.new(
                    0.25,
                    Color3.fromRGB(
                        255,
                        100,
                        120
                    )
                ),

                ColorSequenceKeypoint.new(
                    0.5,
                    Color3.fromRGB(
                        80,
                        0,
                        10
                    )
                ),

                ColorSequenceKeypoint.new(
                    0.75,
                    Color3.fromRGB(
                        255,
                        0,
                        40
                    )
                ),

                ColorSequenceKeypoint.new(
                    1,
                    Color3.fromRGB(
                        255,
                        0,
                        20
                    )
                ),

            })

        OuterGradient.Parent =
            OuterStroke


        --------------------------------------------------------
        -- 内部反向环
        --------------------------------------------------------

        local InnerRing =
            Instance.new(
                "Frame"
            )

        InnerRing.AnchorPoint =
            Vector2.new(
                0.5,
                0.5
            )

        InnerRing.Position =
            UDim2.fromScale(
                0.5,
                0.33
            )

        InnerRing.Size =
            UDim2.fromOffset(
                94,
                94
            )

        InnerRing.BackgroundTransparency =
            1

        InnerRing.ZIndex =
            23

        InnerRing.Parent =
            Center


        local InnerCorner =
            Instance.new(
                "UICorner"
            )

        InnerCorner.CornerRadius =
            UDim.new(
                1,
                0
            )

        InnerCorner.Parent =
            InnerRing


        local InnerStroke =
            Instance.new(
                "UIStroke"
            )

        InnerStroke.Color =
            Color3.fromRGB(
                255,
                45,
                70
            )

        InnerStroke.Thickness =
            1.25

        InnerStroke.Transparency =
            0.34

        InnerStroke.Parent =
            InnerRing


        local InnerGradient =
            Instance.new(
                "UIGradient"
            )

        InnerGradient.Transparency =
            NumberSequence.new({

                NumberSequenceKeypoint.new(
                    0,
                    0
                ),

                NumberSequenceKeypoint.new(
                    0.35,
                    1
                ),

                NumberSequenceKeypoint.new(
                    0.7,
                    0.15
                ),

                NumberSequenceKeypoint.new(
                    1,
                    0
                ),

            })

        InnerGradient.Parent =
            InnerStroke


        --------------------------------------------------------
        -- 中央核心点
        --------------------------------------------------------

        local Core =
            Instance.new(
                "Frame"
            )

        Core.AnchorPoint =
            Vector2.new(
                0.5,
                0.5
            )

        Core.Position =
            UDim2.fromScale(
                0.5,
                0.33
            )

        Core.Size =
            UDim2.fromOffset(
                32,
                32
            )

        Core.BackgroundColor3 =
            Color3.fromRGB(
                255,
                15,
                45
            )

        Core.BackgroundTransparency =
            0.08

        Core.BorderSizePixel =
            0

        Core.ZIndex =
            25

        Core.Parent =
            Center


        local CoreCorner =
            Instance.new(
                "UICorner"
            )

        CoreCorner.CornerRadius =
            UDim.new(
                1,
                0
            )

        CoreCorner.Parent =
            Core


        local CoreScale =
            Instance.new(
                "UIScale"
            )

        CoreScale.Scale =
            1

        CoreScale.Parent =
            Core


        --------------------------------------------------------
        -- CART3R 标题红色残影
        --------------------------------------------------------

        local TitleGlow =
            Instance.new(
                "TextLabel"
            )

        TitleGlow.AnchorPoint =
            Vector2.new(
                0.5,
                0
            )

        TitleGlow.Position =
            UDim2.new(
                0.5,
                2,
                0.53,
                2
            )

        TitleGlow.Size =
            UDim2.new(
                1,
                0,
                0,
                50
            )

        TitleGlow.BackgroundTransparency =
            1

        TitleGlow.Text =
            "CART3R"

        TitleGlow.Font =
            Enum.Font.GothamBlack

        TitleGlow.TextSize =
            CTX.IsMobile
                and 37
                or 44

        TitleGlow.TextColor3 =
            Color3.fromRGB(
                255,
                0,
                35
            )

        TitleGlow.TextTransparency =
            0.47

        TitleGlow.TextStrokeColor3 =
            Color3.fromRGB(
                255,
                0,
                30
            )

        TitleGlow.TextStrokeTransparency =
            0.15

        TitleGlow.ZIndex =
            25

        TitleGlow.Parent =
            Center


        --------------------------------------------------------
        -- CART3R 主标题
        --------------------------------------------------------

        local Title =
            Instance.new(
                "TextLabel"
            )

        Title.AnchorPoint =
            Vector2.new(
                0.5,
                0
            )

        Title.Position =
            UDim2.new(
                0.5,
                0,
                0.53,
                0
            )

        Title.Size =
            UDim2.new(
                1,
                0,
                0,
                50
            )

        Title.BackgroundTransparency =
            1

        Title.Text =
            "CART3R"

        Title.Font =
            Enum.Font.GothamBlack

        Title.TextSize =
            CTX.IsMobile
                and 37
                or 44

        Title.TextColor3 =
            Color3.fromRGB(
                245,
                245,
                248
            )

        Title.TextStrokeColor3 =
            Color3.fromRGB(
                130,
                0,
                20
            )

        Title.TextStrokeTransparency =
            0.3

        Title.ZIndex =
            27

        Title.Parent =
            Center


        --------------------------------------------------------
        -- 标题内部扫光
        --------------------------------------------------------

        local TitleGradient =
            Instance.new(
                "UIGradient"
            )

        TitleGradient.Color =
            ColorSequence.new({

                ColorSequenceKeypoint.new(
                    0,
                    Color3.fromRGB(
                        130,
                        130,
                        135
                    )
                ),

                ColorSequenceKeypoint.new(
                    0.4,
                    Color3.fromRGB(
                        245,
                        245,
                        248
                    )
                ),

                ColorSequenceKeypoint.new(
                    0.5,
                    Color3.fromRGB(
                        255,
                        40,
                        65
                    )
                ),

                ColorSequenceKeypoint.new(
                    0.6,
                    Color3.fromRGB(
                        255,
                        255,
                        255
                    )
                ),

                ColorSequenceKeypoint.new(
                    1,
                    Color3.fromRGB(
                        125,
                        125,
                        130
                    )
                ),

            })

        TitleGradient.Offset =
            Vector2.new(
                -1,
                0
            )

        TitleGradient.Parent =
            Title


        --------------------------------------------------------
        -- 系统状态标题
        --------------------------------------------------------

        local Status =
            Instance.new(
                "TextLabel"
            )

        Status.AnchorPoint =
            Vector2.new(
                0.5,
                0
            )

        Status.Position =
            UDim2.new(
                0.5,
                0,
                0.69,
                0
            )

        Status.Size =
            UDim2.new(
                1,
                -30,
                0,
                25
            )

        Status.BackgroundTransparency =
            1

        Status.Text =
            "CRIMSON CORE INITIALIZING"

        Status.Font =
            Enum.Font.GothamMedium

        Status.TextSize =
            CTX.IsMobile
                and 13
                or 14

        Status.TextColor3 =
            Color3.fromRGB(
                255,
                70,
                90
            )

        Status.TextTransparency =
            0.05

        Status.ZIndex =
            27

        Status.Parent =
            Center


        --------------------------------------------------------
        -- 描述
        --------------------------------------------------------

        local Description =
            Instance.new(
                "TextLabel"
            )

        Description.AnchorPoint =
            Vector2.new(
                0.5,
                0
            )

        Description.Position =
            UDim2.new(
                0.5,
                0,
                0.77,
                0
            )

        Description.Size =
            UDim2.new(
                1,
                -20,
                0,
                22
            )

        Description.BackgroundTransparency =
            1

        Description.Text =
            "读取玩家与游戏信息"

        Description.Font =
            Enum.Font.Gotham

        Description.TextSize =
            CTX.IsMobile
                and 11
                or 12

        Description.TextColor3 =
            Color3.fromRGB(
                150,
                150,
                158
            )

        Description.ZIndex =
            27

        Description.Parent =
            Center


        --------------------------------------------------------
        -- 进度条背景
        --------------------------------------------------------

        local ProgressBack =
            Instance.new(
                "Frame"
            )

        ProgressBack.AnchorPoint =
            Vector2.new(
                0.5,
                0
            )

        ProgressBack.Position =
            UDim2.new(
                0.5,
                0,
                0.88,
                0
            )

        ProgressBack.Size =
            UDim2.new(
                0.72,
                0,
                0,
                4
            )

        ProgressBack.BackgroundColor3 =
            Color3.fromRGB(
                35,
                35,
                40
            )

        ProgressBack.BorderSizePixel =
            0

        ProgressBack.ZIndex =
            27

        ProgressBack.Parent =
            Center


        local ProgressCorner =
            Instance.new(
                "UICorner"
            )

        ProgressCorner.CornerRadius =
            UDim.new(
                1,
                0
            )

        ProgressCorner.Parent =
            ProgressBack


        --------------------------------------------------------
        -- 进度条
        --------------------------------------------------------

        local Progress =
            Instance.new(
                "Frame"
            )

        Progress.Size =
            UDim2.fromScale(
                0.08,
                1
            )

        Progress.BackgroundColor3 =
            Color3.fromRGB(
                255,
                20,
                50
            )

        Progress.BorderSizePixel =
            0

        Progress.ZIndex =
            28

        Progress.Parent =
            ProgressBack


        local ProgressCorner2 =
            Instance.new(
                "UICorner"
            )

        ProgressCorner2.CornerRadius =
            UDim.new(
                1,
                0
            )

        ProgressCorner2.Parent =
            Progress


        local ProgressGradient =
            Instance.new(
                "UIGradient"
            )

        ProgressGradient.Color =
            ColorSequence.new({

                ColorSequenceKeypoint.new(
                    0,
                    Color3.fromRGB(
                        100,
                        0,
                        15
                    )
                ),

                ColorSequenceKeypoint.new(
                    0.55,
                    Color3.fromRGB(
                        255,
                        20,
                        48
                    )
                ),

                ColorSequenceKeypoint.new(
                    0.82,
                    Color3.fromRGB(
                        255,
                        160,
                        170
                    )
                ),

                ColorSequenceKeypoint.new(
                    1,
                    Color3.fromRGB(
                        255,
                        20,
                        50
                    )
                ),

            })

        ProgressGradient.Parent =
            Progress


        --------------------------------------------------------
        -- 扫描线
        --------------------------------------------------------

        local ScanLine =
            Instance.new(
                "Frame"
            )

        ScanLine.Position =
            UDim2.fromScale(
                0,
                -0.05
            )

        ScanLine.Size =
            UDim2.new(
                1,
                0,
                0,
                2
            )

        ScanLine.BackgroundColor3 =
            Color3.fromRGB(
                255,
                20,
                45
            )

        ScanLine.BackgroundTransparency =
            0.52

        ScanLine.BorderSizePixel =
            0

        ScanLine.ZIndex =
            12

        ScanLine.Parent =
            Background


        local ScanGradient =
            Instance.new(
                "UIGradient"
            )

        ScanGradient.Transparency =
            NumberSequence.new({

                NumberSequenceKeypoint.new(
                    0,
                    1
                ),

                NumberSequenceKeypoint.new(
                    0.2,
                    0.7
                ),

                NumberSequenceKeypoint.new(
                    0.5,
                    0
                ),

                NumberSequenceKeypoint.new(
                    0.8,
                    0.7
                ),

                NumberSequenceKeypoint.new(
                    1,
                    1
                ),

            })

        ScanGradient.Parent =
            ScanLine


        --------------------------------------------------------
        -- 粒子容器
        --------------------------------------------------------

        local ParticleLayer =
            Instance.new(
                "Frame"
            )

        ParticleLayer.Size =
            UDim2.fromScale(
                1,
                1
            )

        ParticleLayer.BackgroundTransparency =
            1

        ParticleLayer.ClipsDescendants =
            true

        ParticleLayer.ZIndex =
            8

        ParticleLayer.Parent =
            Background


        --------------------------------------------------------
        -- 系统状态
        --------------------------------------------------------

        local Alive =
            true

        local CurrentStep =
            1

        local TotalSteps =
            4


        --------------------------------------------------------
        -- 加载对象兼容层
        --------------------------------------------------------

        CTX.BootLoading = {}


        function CTX.BootLoading:SetMessage(
            Text
        )

            if
                not Alive
            then
                return
            end

            Status.Text =
                tostring(
                    Text
                    or
                    ""
                )
        end


        function CTX.BootLoading:SetDescription(
            Text
        )

            if
                not Alive
            then
                return
            end

            Description.Text =
                tostring(
                    Text
                    or
                    ""
                )
        end


        function CTX.BootLoading:SetCurrentStep(
            Step
        )

            if
                not Alive
            then
                return
            end

            CurrentStep =
                math.clamp(
                    tonumber(
                        Step
                    )
                    or
                    1,

                    1,

                    TotalSteps
                )

            local Ratio =
                CurrentStep
                /
                TotalSteps

            TweenService:
                Create(
                    Progress,

                    TweenInfo.new(
                        0.48,
                        Enum.EasingStyle.Quint,
                        Enum.EasingDirection.Out
                    ),

                    {
                        Size =
                            UDim2.fromScale(
                                Ratio,
                                1
                            )
                    }
                ):
                Play()
        end


        --------------------------------------------------------
        -- Destroy 带华丽结束动画
        --------------------------------------------------------

        function CTX.BootLoading:Destroy()

            if
                not Alive
            then
                return
            end

            Alive =
                false


            Status.Text =
                "CRIMSON CORE ONLINE"

            Description.Text =
                "SYSTEM READY"


            TweenService:
                Create(
                    Progress,

                    TweenInfo.new(
                        0.2,
                        Enum.EasingStyle.Quint,
                        Enum.EasingDirection.Out
                    ),

                    {
                        Size =
                            UDim2.fromScale(
                                1,
                                1
                            )
                    }
                ):
                Play()


            ----------------------------------------------------
            -- 核心闪光
            ----------------------------------------------------

            TweenService:
                Create(
                    CoreScale,

                    TweenInfo.new(
                        0.22,
                        Enum.EasingStyle.Back,
                        Enum.EasingDirection.Out
                    ),

                    {
                        Scale =
                            2.4
                    }
                ):
                Play()


            ----------------------------------------------------
            -- 整体快速放大一点
            ----------------------------------------------------

            TweenService:
                Create(
                    CenterScale,

                    TweenInfo.new(
                        0.3,
                        Enum.EasingStyle.Back,
                        Enum.EasingDirection.Out
                    ),

                    {
                        Scale =
                            1.06
                    }
                ):
                Play()


            task.wait(
                0.22
            )


            ----------------------------------------------------
            -- 整体收缩
            ----------------------------------------------------

            TweenService:
                Create(
                    CenterScale,

                    TweenInfo.new(
                        0.32,
                        Enum.EasingStyle.Quint,
                        Enum.EasingDirection.In
                    ),

                    {
                        Scale =
                            0.82
                    }
                ):
                Play()


            ----------------------------------------------------
            -- 背景淡出
            ----------------------------------------------------

            TweenService:
                Create(
                    Background,

                    TweenInfo.new(
                        0.42,
                        Enum.EasingStyle.Quad,
                        Enum.EasingDirection.Out
                    ),

                    {
                        BackgroundTransparency =
                            1
                    }
                ):
                Play()


            TweenService:
                Create(
                    CrimsonAura,

                    TweenInfo.new(
                        0.32
                    ),

                    {
                        BackgroundTransparency =
                            1
                    }
                ):
                Play()


            TweenService:
                Create(
                    Title,

                    TweenInfo.new(
                        0.26
                    ),

                    {
                        TextTransparency =
                            1,

                        TextStrokeTransparency =
                            1
                    }
                ):
                Play()


            TweenService:
                Create(
                    TitleGlow,

                    TweenInfo.new(
                        0.23
                    ),

                    {
                        TextTransparency =
                            1,

                        TextStrokeTransparency =
                            1
                    }
                ):
                Play()


            TweenService:
                Create(
                    Status,

                    TweenInfo.new(
                        0.25
                    ),

                    {
                        TextTransparency =
                            1
                    }
                ):
                Play()


            TweenService:
                Create(
                    Description,

                    TweenInfo.new(
                        0.25
                    ),

                    {
                        TextTransparency =
                            1
                    }
                ):
                Play()

----------------------------------------------------
-- 最终整体渐隐
----------------------------------------------------

local FadeDuration =
    0.65


local FadeObjects =
    BootGui:
        GetDescendants()


for _, Object in ipairs(
    FadeObjects
) do

    if Object:IsA(
        "Frame"
    ) then

        TweenService:
            Create(
                Object,

                TweenInfo.new(
                    FadeDuration,
                    Enum.EasingStyle.Quad,
                    Enum.EasingDirection.Out
                ),

                {
                    BackgroundTransparency =
                        1
                }
            ):
            Play()


    elseif Object:IsA(
        "TextLabel"
    )
    or Object:IsA(
        "TextButton"
    )
    or Object:IsA(
        "TextBox"
    ) then

        TweenService:
            Create(
                Object,

                TweenInfo.new(
                    FadeDuration,
                    Enum.EasingStyle.Quad,
                    Enum.EasingDirection.Out
                ),

                {
                    BackgroundTransparency =
                        1,

                    TextTransparency =
                        1,

                    TextStrokeTransparency =
                        1
                }
            ):
            Play()


    elseif Object:IsA(
        "ImageLabel"
    )
    or Object:IsA(
        "ImageButton"
    ) then

        TweenService:
            Create(
                Object,

                TweenInfo.new(
                    FadeDuration,
                    Enum.EasingStyle.Quad,
                    Enum.EasingDirection.Out
                ),

                {
                    BackgroundTransparency =
                        1,

                    ImageTransparency =
                        1
                }
            ):
            Play()


    elseif Object:IsA(
        "UIStroke"
    ) then

        TweenService:
            Create(
                Object,

                TweenInfo.new(
                    FadeDuration,
                    Enum.EasingStyle.Quad,
                    Enum.EasingDirection.Out
                ),

                {
                    Transparency =
                        1
                }
            ):
            Play()
    end
end

            --------------------------------------------------------
-- 等 Loading 完全消失以后
-- 再显示主 UI
--------------------------------------------------------

task.delay(
    0.7,

    function()

        ------------------------------------------------
        -- 先删除启动界面
        ------------------------------------------------

        if
            BootGui
            and
            BootGui.Parent
        then

            BootGui:
                Destroy()
        end


        ------------------------------------------------
        -- 获取主窗口
        ------------------------------------------------

        local Window =
            CTX.Window

        if
            not Window
            or
            not Window.MainFrame
        then
            return
        end


        local MainFrame =
            Window.MainFrame


        ------------------------------------------------
        -- 到这里才显示主 UI
        ------------------------------------------------

        Window:
    Toggle()


        ------------------------------------------------
        -- 找已经存在的打开动画 UIScale
        ------------------------------------------------

        local OpenScale =
            MainFrame:
                FindFirstChild(
                    "CART3R_BOOT_OPEN_SCALE"
                )


        ------------------------------------------------
        -- 没有就创建
        ------------------------------------------------

        if
            not OpenScale
            or
            not OpenScale:IsA(
                "UIScale"
            )
        then

            if OpenScale then
                OpenScale:
                    Destroy()
            end


            OpenScale =
                Instance.new(
                    "UIScale"
                )

            OpenScale.Name =
                "CART3R_BOOT_OPEN_SCALE"

            OpenScale.Parent =
                MainFrame
        end


        ------------------------------------------------
        -- 初始缩小
        ------------------------------------------------

        OpenScale.Scale =
            0.80


        ------------------------------------------------
        -- 第一段：弹大
        ------------------------------------------------

        local OpenTween =
            CTX.TweenService:
                Create(
                    OpenScale,

                    TweenInfo.new(
                        0.32,
                        Enum.EasingStyle.Back,
                        Enum.EasingDirection.Out
                    ),

                    {
                        Scale =
                            1.055
                    }
                )


        ------------------------------------------------
        -- 第二段：回弹
        ------------------------------------------------

        local SettleTween =
            CTX.TweenService:
                Create(
                    OpenScale,

                    TweenInfo.new(
                        0.14,
                        Enum.EasingStyle.Quad,
                        Enum.EasingDirection.Out
                    ),

                    {
                        Scale =
                            1
                    }
                )


        ------------------------------------------------
        -- 播放
        ------------------------------------------------

        OpenTween:
            Play()


        OpenTween.Completed:
            Once(
                function()

                    if
                        OpenScale
                        and
                        OpenScale.Parent
                    then

                        SettleTween:
                            Play()
                    end

                end
            )

    end
)
        end


        CTX.BootLoading.Close =
            CTX.BootLoading.Destroy


        --------------------------------------------------------
        -- 兼容原脚本 BootStep
        --------------------------------------------------------

        CTX.BootStep =
            function(
                Step,
                Message,
                Desc
            )

                if
                    not CTX.BootLoading
                then
                    return
                end

                pcall(
                    function()

                        CTX.BootLoading:
                            SetCurrentStep(
                                Step
                            )

                        if Message then

                            CTX.BootLoading:
                                SetMessage(
                                    Message
                                )
                        end

                        if Desc then

                            CTX.BootLoading:
                                SetDescription(
                                    Desc
                                )
                        end
                    end
                )
            end


        --------------------------------------------------------
        -- 开场 Q 弹
        --------------------------------------------------------

        TweenService:
            Create(
                CenterScale,

                TweenInfo.new(
                    0.65,
                    Enum.EasingStyle.Back,
                    Enum.EasingDirection.Out
                ),

                {
                    Scale =
                        1
                }
            ):
            Play()


        --------------------------------------------------------
        -- 标题不断扫光
        --------------------------------------------------------

        task.spawn(
            function()

                while
                    Alive
                    and
                    BootGui.Parent
                do

                    TitleGradient.Offset =
                        Vector2.new(
                            -1.2,
                            0
                        )

                    local Tween =
                        TweenService:
                            Create(
                                TitleGradient,

                                TweenInfo.new(
                                    1.15,
                                    Enum.EasingStyle.Quint,
                                    Enum.EasingDirection.InOut
                                ),

                                {
                                    Offset =
                                        Vector2.new(
                                            1.2,
                                            0
                                        )
                                }
                            )

                    Tween:
                        Play()

                    Tween.Completed:
                        Wait()

                    task.wait(
                        0.5
                    )
                end
            end
        )


        --------------------------------------------------------
        -- 环旋转
        --------------------------------------------------------

        task.spawn(
            function()

                while
                    Alive
                    and
                    BootGui.Parent
                do

                    local DT =
                        RunService.RenderStepped:
                            Wait()

                    OuterGradient.Rotation +=
                        DT * 95

                    InnerGradient.Rotation -=
                        DT * 145

                end
            end
        )


        --------------------------------------------------------
        -- 核心呼吸
        --------------------------------------------------------

        task.spawn(
            function()

                while
                    Alive
                    and
                    BootGui.Parent
                do

                    TweenService:
                        Create(
                            CoreScale,

                            TweenInfo.new(
                                0.65,
                                Enum.EasingStyle.Sine,
                                Enum.EasingDirection.InOut
                            ),

                            {
                                Scale =
                                    1.35
                            }
                        ):
                        Play()

                    TweenService:
                        Create(
                            Core,

                            TweenInfo.new(
                                0.65
                            ),

                            {
                                BackgroundTransparency =
                                    0.28
                            }
                        ):
                        Play()

                    task.wait(
                        0.65
                    )

                    if not Alive then
                        break
                    end

                    TweenService:
                        Create(
                            CoreScale,

                            TweenInfo.new(
                                0.65,
                                Enum.EasingStyle.Sine,
                                Enum.EasingDirection.InOut
                            ),

                            {
                                Scale =
                                    0.9
                            }
                        ):
                        Play()

                    TweenService:
                        Create(
                            Core,

                            TweenInfo.new(
                                0.65
                            ),

                            {
                                BackgroundTransparency =
                                    0.04
                            }
                        ):
                        Play()

                    task.wait(
                        0.65
                    )
                end
            end
        )


        --------------------------------------------------------
        -- 背景红光呼吸
        --------------------------------------------------------

        task.spawn(
            function()

                while
                    Alive
                    and
                    BootGui.Parent
                do

                    TweenService:
                        Create(
                            CrimsonAura,

                            TweenInfo.new(
                                1.5,
                                Enum.EasingStyle.Sine,
                                Enum.EasingDirection.InOut
                            ),

                            {
                                BackgroundTransparency =
                                    0.68
                            }
                        ):
                        Play()

                    task.wait(
                        1.5
                    )

                    if not Alive then
                        break
                    end

                    TweenService:
                        Create(
                            CrimsonAura,

                            TweenInfo.new(
                                1.5,
                                Enum.EasingStyle.Sine,
                                Enum.EasingDirection.InOut
                            ),

                            {
                                BackgroundTransparency =
                                    0.88
                            }
                        ):
                        Play()

                    task.wait(
                        1.5
                    )
                end
            end
        )


        --------------------------------------------------------
        -- 全屏扫描线
        --------------------------------------------------------

        task.spawn(
            function()

                while
                    Alive
                    and
                    BootGui.Parent
                do

                    ScanLine.Position =
                        UDim2.fromScale(
                            0,
                            -0.05
                        )

                    local ScanTween =
                        TweenService:
                            Create(
                                ScanLine,

                                TweenInfo.new(
                                    2.2,
                                    Enum.EasingStyle.Linear
                                ),

                                {
                                    Position =
                                        UDim2.fromScale(
                                            0,
                                            1.05
                                        )
                                }
                            )

                    ScanTween:
                        Play()

                    ScanTween.Completed:
                        Wait()

                    task.wait(
                        0.4
                    )
                end
            end
        )


        --------------------------------------------------------
        -- 标题轻微故障抖动
        --------------------------------------------------------

        task.spawn(
            function()

                local RandomObject =
                    Random.new()

                while
                    Alive
                    and
                    BootGui.Parent
                do

                    task.wait(
                        RandomObject:
                            NextNumber(
                                1.5,
                                3.8
                            )
                    )

                    if not Alive then
                        break
                    end

                    local Original =
                        Title.Position

                    for _ =
                        1,
                        3
                    do

                        Title.Position =
                            Original
                            +
                            UDim2.fromOffset(
                                RandomObject:
                                    NextInteger(
                                        -3,
                                        3
                                    ),

                                RandomObject:
                                    NextInteger(
                                        -1,
                                        1
                                    )
                            )

                        TitleGlow.Position =
                            Title.Position
                            +
                            UDim2.fromOffset(
                                3,
                                2
                            )

                        task.wait(
                            0.025
                        )
                    end

                    Title.Position =
                        Original

                    TitleGlow.Position =
                        UDim2.new(
                            0.5,
                            2,
                            0.53,
                            2
                        )
                end
            end
        )


        --------------------------------------------------------
        -- 红色粒子
        --------------------------------------------------------

        task.spawn(
            function()

                local RandomObject =
                    Random.new()

                while
                    Alive
                    and
                    BootGui.Parent
                do

                    local Particle =
                        Instance.new(
                            "Frame"
                        )

                    local Size =
                        RandomObject:
                            NextInteger(
                                2,
                                5
                            )

                    Particle.Size =
                        UDim2.fromOffset(
                            Size,
                            Size
                        )

                    Particle.Position =
                        UDim2.new(
                            RandomObject:
                                NextNumber(
                                    0.08,
                                    0.92
                                ),

                            0,

                            RandomObject:
                                NextNumber(
                                    0.7,
                                    1
                                ),

                            0
                        )

                    Particle.BackgroundColor3 =
                        Color3.fromRGB(
                            255,
                            RandomObject:
                                NextInteger(
                                    5,
                                    50
                                ),

                            RandomObject:
                                NextInteger(
                                    20,
                                    70
                                )
                        )

                    Particle.BackgroundTransparency =
                        RandomObject:
                            NextNumber(
                                0.1,
                                0.55
                            )

                    Particle.BorderSizePixel =
                        0

                    Particle.ZIndex =
                        9

                    Particle.Parent =
                        ParticleLayer


                    local Corner =
                        Instance.new(
                            "UICorner"
                        )

                    Corner.CornerRadius =
                        UDim.new(
                            1,
                            0
                        )

                    Corner.Parent =
                        Particle


                    local Duration =
                        RandomObject:
                            NextNumber(
                                1.2,
                                2.8
                            )


                    local Drift =
                        RandomObject:
                            NextInteger(
                                -45,
                                45
                            )


                    TweenService:
                        Create(
                            Particle,

                            TweenInfo.new(
                                Duration,
                                Enum.EasingStyle.Quad,
                                Enum.EasingDirection.Out
                            ),

                            {
                                Position =
                                    Particle.Position
                                    +
                                    UDim2.new(
                                        0,
                                        Drift,

                                        -0.5,
                                        -80
                                    ),

                                BackgroundTransparency =
                                    1
                            }
                        ):
                        Play()


                    task.delay(
                        Duration
                        +
                        0.05,

                        function()

                            if Particle then

                                Particle:
                                    Destroy()
                            end
                        end
                    )


                    task.wait(
                        CTX.IsMobile
                            and 0.12
                            or 0.075
                    )
                end
            end
        )


        --------------------------------------------------------
        -- 默认第一阶段
        --------------------------------------------------------

        CTX.BootStep(
            2,
            "CRIMSON CORE INITIALIZING",
            "正在建立 CART3R 核心界面"
        )

    end
)

--============================================================
-- WINDOW
--============================================================

CART3R_Module(
    "WINDOW",

    function()

        local Library =
            CTX.Library

        local C =
            CTX.C

        CTX.Window =
            Library:CreateWindow({

                Title =
                    "CART3R",

                Footer =
                    "OBSIDIAN • CRIMSON V8",

                Icon =
                    nil,

                IconSize =
                    UDim2.fromOffset(
                        0,
                        0
                    ),

SearchbarSize =
    CTX.IsMobile
    and
    UDim2.fromOffset(
        175,
        30
    )
    or
    UDim2.fromOffset(
        215,
        32
    ),

                Size =
                    CTX.IsMobile
                    and
                    UDim2.fromOffset(
                        620,
                        430
                    )
                    or
                    UDim2.fromOffset(
                        730,
                        510
                    ),

                Center =
                    true,

                AutoShow =
                    false,

                Resizable =
                    true,

                NotifySide =
                    "Right",

                ShowCustomCursor =
                    false,

                BackgroundImage =
                    CTX.ACTIVE_BACKGROUND,

                EnableCompacting =
                    true,

                SidebarCompacted =
                    true,

                SidebarCompactWidth =
                    54,

                MinSidebarWidth =
                    54,

                EnableSidebarResize =
                    false,

                CornerRadius =
                    9,

                TabButtonsStyle = {

                    Gap =
                        5,

                    Padding =
                        4,

                    CornerRadius =
                        9,

                    Indicator =
                        true,

                    IndicatorWidth =
                        3,

                    IndicatorHeight =
                        24,
                },

                Animations = {

                    ToggleWindow =
                        true,

                    TabSwitch =
                        true,

                    Groupbox =
                        true,

                    Dropdown =
                        true,

                    KeyPicker =
                        true,
                },

                TabTransitionTime =
                    0.18,

                TabSwipeOffset =
                    14,

                TabSwipeFrom =
                    "right",

                ShowMobileButtons =
                    false,

                MobileButtonsSide =
                    "Left",
            })

--------------------------------------------------------
-- 启动动画没结束之前，先隐藏主 UI
--------------------------------------------------------

if
    CTX.Window
    and
    CTX.Window.MainFrame
then

    CTX.Window.MainFrame.Visible =
        false
end

        local Window =
            CTX.Window

        pcall(
            function()

                Window:SetCompact(
                    true
                )

            end
        )

        pcall(
            function()

                Window:SetAnimations(
                    {
                        ToggleWindow = true,
                        TabSwitch = true,
                        Groupbox = true,
                        Dropdown = true,
                        KeyPicker = true,
                    },
                    0.18,
                    14,
                    "right"
                )

            end
        )

        if
            CTX.ACTIVE_BACKGROUND
            and
            CTX.ACTIVE_BACKGROUND ~= ""
        then

            pcall(
                function()

                    Window:
                        SetBackgroundImage(
                            CTX.ACTIVE_BACKGROUND
                        )

                end
            )
        end

        --------------------------------------------------------
        -- ROUND MOBILE BUTTON
        --------------------------------------------------------

        CTX.MakeRoundButton =
            function(
                Handle,
                Position
            )

                if
                    not Handle
                    or
                    not Handle.Button
                then

                    return
                end

                local Button =
                    Handle.Button

                Button.Size =
                    UDim2.fromOffset(
                        44,
                        44
                    )

                Button.Position =
                    Position

                Button.BackgroundColor3 =
                    C.Main

                Button.BackgroundTransparency =
                    0.06

                local Corner =
                    Button:
                        FindFirstChildOfClass(
                            "UICorner"
                        )

                if not Corner then

                    Corner =
                        Instance.new(
                            "UICorner"
                        )

                    Corner.Parent =
                        Button
                end

                Corner.CornerRadius =
                    UDim.new(
                        1,
                        0
                    )

                local Stroke =
                    Button:
                        FindFirstChildOfClass(
                            "UIStroke"
                        )

                if Stroke then

                    Stroke.Color =
                        C.Accent

                    Stroke.Transparency =
                        0.22
                end
            end


            pcall(
                function()

                    CTX.RoundToggleButton =
                        Library:
                            AddDraggableImageButton({

                                Icon =
                                    CTX.CART3R_MINI_LOGO,

                                IconSize =
                                    30,

                                ExcludeDragging =
                                    false,

                                Callback =
    function()

        ------------------------------------------------
        -- 获取整个 CART3R 主界面
        ------------------------------------------------

        local MainFrame =
            Window.MainFrame

        ------------------------------------------------
        -- 正常打开 / 关闭窗口
        ------------------------------------------------

------------------------------------------------
-- 小圆球按压回弹
------------------------------------------------

pcall(
    function()

        local Button =
            CTX.RoundToggleButton

        if
            not Button
            or
            not Button:IsA(
                "GuiObject"
            )
        then
            return
        end


        local BallScale =
            Button:
                FindFirstChild(
                    "CART3R_BALL_BOUNCE"
                )

        if not BallScale then

            BallScale =
                Instance.new(
                    "UIScale"
                )

            BallScale.Name =
                "CART3R_BALL_BOUNCE"

            BallScale.Scale =
                1

            BallScale.Parent =
                Button
        end


        BallScale.Scale =
            0.84


        CTX.TweenService:
            Create(
                BallScale,

                TweenInfo.new(
                    0.26,
                    Enum.EasingStyle.Back,
                    Enum.EasingDirection.Out
                ),

                {
                    Scale =
                        1
                }
            ):
            Play()

    end
)

        Window:
            Toggle()


        ------------------------------------------------
        -- 等 Window:Toggle 完成以后
        -- 再判断这次是不是“打开”
        ------------------------------------------------

        task.defer(
            function()

                task.wait()

                ------------------------------------------------
                -- 防止 MainFrame 不存在时报错
                ------------------------------------------------

                if
                    not MainFrame
                    or
                    not MainFrame.Parent
                then
                    return
                end


                ------------------------------------------------
                -- 如果现在已经隐藏
                -- 说明这次点击是在关闭 UI
                -- 不播放打开动画
                ------------------------------------------------

                if
                    MainFrame.Visible
                    ==
                    false
                then

                    return
                end


                ------------------------------------------------
                -- 找以前创建的 UIScale
                ------------------------------------------------

                local BounceScale =
                    MainFrame:
                        FindFirstChild(
                            "CART3R_UI_OPEN_BOUNCE"
                        )


                ------------------------------------------------
                -- 第一次没有就创建
                ------------------------------------------------

                if
                    not BounceScale
                    or
                    not BounceScale:
                        IsA(
                            "UIScale"
                        )
                then

                    if BounceScale then
                        BounceScale:
                            Destroy()
                    end

                    BounceScale =
                        Instance.new(
                            "UIScale"
                        )

                    BounceScale.Name =
                        "CART3R_UI_OPEN_BOUNCE"

                    BounceScale.Scale =
                        1

                    BounceScale.Parent =
                        MainFrame
                end


                ------------------------------------------------
                -- 每次打开都从 82% 大小开始
                ------------------------------------------------

                BounceScale.Scale =
                    0.82


                ------------------------------------------------
                -- 第一段动画
                --
                -- 82%
                -- ↓
                -- 106%
                --
                -- 快速弹出来
                ------------------------------------------------

                local OpenBounce =
                    CTX.TweenService:
                        Create(

                            BounceScale,

                            TweenInfo.new(

                                0.26,

                                Enum.EasingStyle.Back,

                                Enum.EasingDirection.Out
                            ),

                            {
                                Scale =
                                    1.06
                            }
                        )


                ------------------------------------------------
                -- 第二段动画
                --
                -- 106%
                -- ↓
                -- 100%
                --
                -- 回弹恢复正常
                ------------------------------------------------

                local BounceBack =
                    CTX.TweenService:
                        Create(

                            BounceScale,

                            TweenInfo.new(

                                0.14,

                                Enum.EasingStyle.Quad,

                                Enum.EasingDirection.Out
                            ),

                            {
                                Scale =
                                    1
                            }
                        )


                ------------------------------------------------
                -- 播放第一段
                ------------------------------------------------

                OpenBounce:
                    Play()


                ------------------------------------------------
                -- 第一段完成以后播放第二段
                ------------------------------------------------

                OpenBounce.Completed:
                    Once(
                        function()

                            if
                                BounceScale
                                and
                                BounceScale.Parent
                            then

                                BounceBack:
                                    Play()

                            end

                        end
                    )

            end
        )

    end,
                            })

                    CTX.MakeRoundButton(
                        CTX.RoundToggleButton,
                        UDim2.fromOffset(
                            14,
                            150
                        )
                    )
                end
            )

        CTX.BootStep(
            3,
            "正在创建分类",
            "准备主页、玩家、自瞄、视觉、音乐与设置"
        )

        print(
            "[CART3R] Window ready"
        )
    end
)

--============================================================
-- CART3R FIXED COMPOSITE UI GLOW
--============================================================

CART3R_Module(
    "CART3R FIXED UI GLOW",

    function()

        local RunService =
            CTX.RunService

        local Window =
            CTX.Window

        if
            not Window
            or
            not Window.MainFrame
        then

            warn(
                "[CART3R] MainFrame not found"
            )

            return
        end

        local MainFrame =
            Window.MainFrame

        --------------------------------------------------------
        -- 清理旧版本残留
        --------------------------------------------------------

        local OldNames = {
            "CART3R_LoopGlow",
            "CART3R_CompositeGradient",
            "CART3RGlowFrame",
            "CART3RBrand",
        }

        for _,
            Name
        in ipairs(
            OldNames
        ) do

            for _,
                Object
            in ipairs(
                MainFrame:
                    GetDescendants()
            ) do

                if
                    Object.Name
                    ==
                    Name
                then

                    pcall(
                        function()

                            Object:
                                Destroy()

                        end
                    )
                end
            end
        end

        --------------------------------------------------------
        -- 允许辉光显示在窗口外沿
        --------------------------------------------------------

        MainFrame.ClipsDescendants =
            false

--------------------------------------------------------
-- CART3R 底部 CRIMSON 能量渗出
--------------------------------------------------------

local OldBottomFX =
    MainFrame:
        FindFirstChild(
            "CART3R_BOTTOM_CRIMSON_FX"
        )

if OldBottomFX then

    OldBottomFX:
        Destroy()
end


--------------------------------------------------------
-- 整个底部 FX 容器
--------------------------------------------------------

local BottomFX =
    Instance.new(
        "Frame"
    )

BottomFX.Name =
    "CART3R_BOTTOM_CRIMSON_FX"

--------------------------------------------------------
-- 红光容器顶部贴住 UI 底边
--------------------------------------------------------

BottomFX.AnchorPoint =
    Vector2.new(
        0,
        0
    )

BottomFX.Position =
    UDim2.new(
        0,
        0,
        1,
        -11
    )

BottomFX.Size =
    UDim2.new(
        1,
        0,
        0,
        105
    )

BottomFX.BackgroundTransparency =
    1

BottomFX.ClipsDescendants =
    false

BottomFX.ZIndex =
    0

BottomFX.Parent =
    MainFrame

--------------------------------------------------------
-- UI 底部粒子专用层
--------------------------------------------------------

local BottomParticleLayer =
    Instance.new(
        "Frame"
    )

BottomParticleLayer.Name =
    "CART3R_BOTTOM_PARTICLES"

BottomParticleLayer.AnchorPoint =
    Vector2.new(
        0,
        1
    )

BottomParticleLayer.Position =
    UDim2.new(
        0,
        0,
        1,
        3
    )

BottomParticleLayer.Size =
    UDim2.new(
        1,
        0,
        0,
        180
    )

BottomParticleLayer.BackgroundTransparency =
    1

BottomParticleLayer.ClipsDescendants =
    false

BottomParticleLayer.ZIndex =
    3

BottomParticleLayer.Parent =
    MainFrame

--------------------------------------------------------
-- 最底部强红核心
--------------------------------------------------------

local BottomCore =
    Instance.new(
        "Frame"
    )

BottomCore.AnchorPoint =
    Vector2.new(
        0.5,
        0
    )

BottomCore.Position =
    UDim2.new(
        0.5,
        0,
        0,
        0
    )

BottomCore.Size =
    UDim2.new(
        0.92,
        0,
        0,
        8
    )

BottomCore.BackgroundColor3 =
    Color3.fromRGB(
        255,
        0,
        35
    )

BottomCore.BackgroundTransparency =
    0.58

BottomCore.BorderSizePixel =
    0

BottomCore.ZIndex =
    0

BottomCore.Parent =
    BottomFX


local BottomCoreGradient =
    Instance.new(
        "UIGradient"
    )

BottomCoreGradient.Transparency =
    NumberSequence.new({

        NumberSequenceKeypoint.new(
            0,
            1
        ),

        NumberSequenceKeypoint.new(
            0.17,
            0.72
        ),

        NumberSequenceKeypoint.new(
            0.5,
            0.08
        ),

        NumberSequenceKeypoint.new(
            0.83,
            0.72
        ),

        NumberSequenceKeypoint.new(
            1,
            1
        ),

    })

BottomCoreGradient.Parent =
    BottomCore


--------------------------------------------------------
-- 中层扩散红光
--------------------------------------------------------

local BottomGlow =
    Instance.new(
        "Frame"
    )

BottomGlow.AnchorPoint =
    Vector2.new(
        0.5,
        0
    )

BottomGlow.Position =
    UDim2.new(
        0.5,
        0,
        0,
        1
    )

BottomGlow.Size =
    UDim2.new(
        0.94,
        0,
        0,
        75
    )

BottomGlow.BackgroundColor3 =
    Color3.fromRGB(
        175,
        0,
        28
    )

BottomGlow.BackgroundTransparency =
    0.78

BottomGlow.BorderSizePixel =
    0

BottomGlow.ZIndex =
    0

BottomGlow.Parent =
    BottomFX


local BottomGlowGradient =
    Instance.new(
        "UIGradient"
    )

BottomGlowGradient.Rotation =
    90

BottomGlowGradient.Transparency =
    NumberSequence.new({

        NumberSequenceKeypoint.new(
            0,
            0.08
        ),

        NumberSequenceKeypoint.new(
            0.18,
            0.28
        ),

        NumberSequenceKeypoint.new(
            0.55,
            0.78
        ),

        NumberSequenceKeypoint.new(
            1,
            1
        ),

    })

BottomGlowGradient.Parent =
    BottomGlow


--------------------------------------------------------
-- 大范围柔光
--------------------------------------------------------

local BottomAura =
    Instance.new(
        "Frame"
    )

BottomAura.AnchorPoint =
    Vector2.new(
        0.5,
        0
    )

BottomAura.Position =
    UDim2.new(
        0.5,
        0,
        0,
        3
    )

BottomAura.Size =
    UDim2.new(
        0.98,
        0,
        0,
        95
    )

BottomAura.BackgroundColor3 =
    Color3.fromRGB(
        110,
        0,
        20
    )

BottomAura.BackgroundTransparency =
    0.94

BottomAura.BorderSizePixel =
    0

BottomAura.ZIndex =
    -1

BottomAura.Parent =
    BottomFX


local BottomAuraGradient =
    Instance.new(
        "UIGradient"
    )

BottomAuraGradient.Rotation =
    90

BottomAuraGradient.Transparency =
    NumberSequence.new({

        NumberSequenceKeypoint.new(
            0,
            0.35
        ),

        NumberSequenceKeypoint.new(
            0.25,
            0.58
        ),

        NumberSequenceKeypoint.new(
            0.65,
            0.88
        ),

        NumberSequenceKeypoint.new(
            1,
            1
        ),

    })

BottomAuraGradient.Parent =
    BottomAura

--------------------------------------------------------
-- 底部红光循环呼吸
--------------------------------------------------------

task.spawn(
    function()

        while
            not CTX.Unloaded
            and
            BottomFX.Parent
        do

            CTX.TweenService:
                Create(
                    BottomCore,

                    TweenInfo.new(
                        1.15,
                        Enum.EasingStyle.Sine,
                        Enum.EasingDirection.InOut
                    ),

                    {
                        BackgroundTransparency =
                            0.18
                    }
                ):
                Play()


            CTX.TweenService:
                Create(
                    BottomGlow,

                    TweenInfo.new(
                        1.15,
                        Enum.EasingStyle.Sine,
                        Enum.EasingDirection.InOut
                    ),

                    {
                        BackgroundTransparency =
                            0.67
                    }
                ):
                Play()


            CTX.TweenService:
                Create(
                    BottomAura,

                    TweenInfo.new(
                        1.15,
                        Enum.EasingStyle.Sine,
                        Enum.EasingDirection.InOut
                    ),

                    {
                        BackgroundTransparency =
                            0.84
                    }
                ):
                Play()


            task.wait(
                1.15
            )


            if
                CTX.Unloaded
                or
                not BottomFX.Parent
            then
                break
            end


            CTX.TweenService:
                Create(
                    BottomCore,

                    TweenInfo.new(
                        1.15,
                        Enum.EasingStyle.Sine,
                        Enum.EasingDirection.InOut
                    ),

                    {
                        BackgroundTransparency =
                            0.55
                    }
                ):
                Play()


            CTX.TweenService:
                Create(
                    BottomGlow,

                    TweenInfo.new(
                        1.15,
                        Enum.EasingStyle.Sine,
                        Enum.EasingDirection.InOut
                    ),

                    {
                        BackgroundTransparency =
                            0.84
                    }
                ):
                Play()


            CTX.TweenService:
                Create(
                    BottomAura,

                    TweenInfo.new(
                        1.15,
                        Enum.EasingStyle.Sine,
                        Enum.EasingDirection.InOut
                    ),

                    {
                        BackgroundTransparency =
                            0.94
                    }
                ):
                Play()


            task.wait(
                1.15
            )
        end
    end
)

--------------------------------------------------------
-- CART3R 底部上升粒子
--------------------------------------------------------

task.spawn(
    function()

        local RNG =
            Random.new()

        while
            not CTX.Unloaded
            and
            BottomFX.Parent
        do

            ------------------------------------------------
            -- UI 隐藏时不要疯狂生成粒子
            ------------------------------------------------

            if MainFrame.Visible then

                local Particle =
                    Instance.new(
                        "Frame"
                    )

                local ParticleSize =
                    RNG:
                        NextInteger(
                            2,
                            CTX.IsMobile
                                and 4
                                or 5
                        )


                ------------------------------------------------
                -- 起点
                ------------------------------------------------

                Particle.AnchorPoint =
                    Vector2.new(
                        0.5,
                        0.5
                    )

                Particle.Position =
                    UDim2.new(

                        RNG:
                            NextNumber(
                                0.04,
                                0.96
                            ),

                        0,

                        1,

                        RNG:
                            NextInteger(
                                -3,
                                5
                            )
                    )


                Particle.Size =
                    UDim2.fromOffset(
                        ParticleSize,
                        ParticleSize
                    )


                ------------------------------------------------
                -- 颜色
                ------------------------------------------------

                local Bright =
                    RNG:
                        NextInteger(
                            0,
                            100
                        )

                if Bright > 70 then

                    Particle.BackgroundColor3 =
                        Color3.fromRGB(
                            255,
                            95,
                            110
                        )

                elseif Bright > 35 then

                    Particle.BackgroundColor3 =
                        Color3.fromRGB(
                            255,
                            25,
                            55
                        )

                else

                    Particle.BackgroundColor3 =
                        Color3.fromRGB(
                            170,
                            0,
                            28
                        )
                end


                Particle.BackgroundTransparency =
                    RNG:
                        NextNumber(
                            0.08,
                            0.48
                        )

                Particle.BorderSizePixel =
                    0

                Particle.ZIndex =
                    1

                Particle.Parent =
    BottomParticleLayer


                ------------------------------------------------
                -- 圆形
                ------------------------------------------------

                local Corner =
                    Instance.new(
                        "UICorner"
                    )

                Corner.CornerRadius =
                    UDim.new(
                        1,
                        0
                    )

                Corner.Parent =
                    Particle


                ------------------------------------------------
                -- 部分粒子增加白红光芯
                ------------------------------------------------

                if
                    Bright
                    >
                    80
                then

                    local Stroke =
                        Instance.new(
                            "UIStroke"
                        )

                    Stroke.Color =
                        Color3.fromRGB(
                            255,
                            80,
                            100
                        )

                    Stroke.Thickness =
                        1

                    Stroke.Transparency =
                        0.25

                    Stroke.Parent =
                        Particle
                end


                ------------------------------------------------
                -- 随机漂移参数
                ------------------------------------------------

                local Life =
                    RNG:
                        NextNumber(
                            1.4,
                            3.2
                        )

                local XDrift =
                    RNG:
                        NextInteger(
                            -55,
                            55
                        )

                local UpDistance =
                    RNG:
                        NextInteger(
                            70,
                            165
                        )


                ------------------------------------------------
                -- 向上飘
                ------------------------------------------------

                ------------------------------------------------
-- 粒子缩放
------------------------------------------------

local ParticleScale =
    Instance.new(
        "UIScale"
    )

ParticleScale.Scale =
    1

ParticleScale.Parent =
    Particle


------------------------------------------------
-- 第一段：先正常往上飘
------------------------------------------------

local FirstLife =
    Life * 0.62

local EndPosition =
    Particle.Position
    +
    UDim2.fromOffset(
        XDrift,
        -UpDistance
    )


CTX.TweenService:
    Create(
        Particle,

        TweenInfo.new(
            FirstLife,
            Enum.EasingStyle.Quad,
            Enum.EasingDirection.Out
        ),

        {
            Position =
                Particle.Position:Lerp(
                    EndPosition,
                    0.62
                )
        }
    ):
    Play()


------------------------------------------------
-- 第二段：最后淡出 + 缩小
------------------------------------------------

task.delay(
    FirstLife,

    function()

        if
            not Particle
            or
            not Particle.Parent
        then
            return
        end


        CTX.TweenService:
            Create(
                Particle,

                TweenInfo.new(
                    Life - FirstLife,
                    Enum.EasingStyle.Quad,
                    Enum.EasingDirection.Out
                ),

                {
                    Position =
                        EndPosition,

                    BackgroundTransparency =
                        1
                }
            ):
            Play()


        CTX.TweenService:
            Create(
                ParticleScale,

                TweenInfo.new(
                    Life - FirstLife,
                    Enum.EasingStyle.Quad,
                    Enum.EasingDirection.In
                ),

                {
                    Scale =
                        0.15
                }
            ):
            Play()


        local Stroke =
            Particle:
                FindFirstChildOfClass(
                    "UIStroke"
                )

        if Stroke then

            CTX.TweenService:
                Create(
                    Stroke,

                    TweenInfo.new(
                        Life - FirstLife
                    ),

                    {
                        Transparency =
                            1
                    }
                ):
                Play()
        end
    end
)


                ------------------------------------------------
                -- 自动销毁
                ------------------------------------------------

                task.delay(
                    Life
                    +
                    0.1,

                    function()

                        if
                            Particle
                            and
                            Particle.Parent
                        then

                            Particle:
                                Destroy()
                        end
                    end
                )
            end


            ------------------------------------------------
            -- 手机少生成一点，避免卡
            ------------------------------------------------

            task.wait(
                CTX.IsMobile
                    and 0.15
                    or 0.09
            )
        end
    end
)

--------------------------------------------------------
-- 底部横向能量扫描
--------------------------------------------------------

local EnergySweep =
    Instance.new(
        "Frame"
    )

EnergySweep.AnchorPoint =
    Vector2.new(
        0.5,
        0.5
    )

EnergySweep.Position =
    UDim2.new(
        -0.15,
        0,
        1,
        -4
    )

EnergySweep.Size =
    UDim2.new(
        0.22,
        0,
        0,
        2
    )

EnergySweep.BackgroundColor3 =
    Color3.fromRGB(
        255,
        100,
        115
    )

EnergySweep.BackgroundTransparency =
    0.05

EnergySweep.BorderSizePixel =
    0

EnergySweep.ZIndex =
    2

EnergySweep.Parent =
    BottomFX


local SweepGradient =
    Instance.new(
        "UIGradient"
    )

SweepGradient.Transparency =
    NumberSequence.new({

        NumberSequenceKeypoint.new(
            0,
            1
        ),

        NumberSequenceKeypoint.new(
            0.45,
            0.3
        ),

        NumberSequenceKeypoint.new(
            0.5,
            0
        ),

        NumberSequenceKeypoint.new(
            0.55,
            0.3
        ),

        NumberSequenceKeypoint.new(
            1,
            1
        ),

    })

SweepGradient.Parent =
    EnergySweep


task.spawn(
    function()

        while
            not CTX.Unloaded
            and
            EnergySweep.Parent
        do

            EnergySweep.Position =
                UDim2.new(
                    -0.15,
                    0,
                    1,
                    -4
                )

            local SweepTween =
                CTX.TweenService:
                    Create(
                        EnergySweep,

                        TweenInfo.new(
                            1.7,
                            Enum.EasingStyle.Quint,
                            Enum.EasingDirection.InOut
                        ),

                        {
                            Position =
                                UDim2.new(
                                    1.15,
                                    0,
                                    1,
                                    -4
                                )
                        }
                    )

            SweepTween:
                Play()

            SweepTween.Completed:
                Wait()

            task.wait(
                0.85
            )
        end
    end
)

        --------------------------------------------------------
        -- CART3R 自定义标题
        -- 不再依赖 Obsidian 自带标题
        --------------------------------------------------------

        local Brand =
            Instance.new(
                "TextLabel"
            )

        Brand.Name =
            "CART3RBrand"

        Brand.BackgroundTransparency =
            1

        Brand.Position =
    UDim2.fromOffset(
        18,
        10
    )

Brand.Size =
    UDim2.fromOffset(
        215,
        30
    )

Brand.Font =
    Enum.Font.GothamBold

Brand.Text =
    "CART3R"

Brand.TextSize =
    18

        Brand.TextXAlignment =
            Enum.TextXAlignment.Left

        Brand.TextYAlignment =
            Enum.TextYAlignment.Center

        Brand.TextColor3 =
            Color3.fromRGB(
                255,
                245,
                245
            )

        Brand.TextStrokeColor3 =
            Color3.fromRGB(
                255,
                20,
                45
            )

        Brand.TextStrokeTransparency =
            0.25

        Brand.ZIndex =
            50

        Brand.Parent =
            MainFrame

--------------------------------------------------------
-- 修复顶部搜索框位置
--------------------------------------------------------

task.defer(function()

    task.wait(0.15)

    local SearchBox = nil

    --------------------------------------------------------
    -- 找真正的顶部搜索框
    --------------------------------------------------------

    for _, Object in ipairs(MainFrame:GetDescendants()) do

        if Object:IsA("TextBox") then

            local Placeholder =
                string.lower(
                    tostring(
                        Object.PlaceholderText or ""
                    )
                )

            if string.find(
                Placeholder,
                "search",
                1,
                true
            ) then

                SearchBox = Object
                break

            end

        end

    end

    --------------------------------------------------------
    -- 找到了搜索框
    --------------------------------------------------------

    if SearchBox then

        local SearchRoot =
            SearchBox.Parent

        if SearchRoot
        and SearchRoot:IsA("GuiObject")
        and SearchRoot.Parent
        and SearchRoot.Parent:IsA("GuiObject") then

            local Parent =
                SearchRoot.Parent

            ------------------------------------------------
            -- 搜索框尺寸
            ------------------------------------------------

            local SearchWidth =
                CTX.IsMobile
                and 185
                or 220

            local SearchHeight =
                CTX.IsMobile
                and 30
                or 32

            SearchRoot.Size =
                UDim2.fromOffset(
                    SearchWidth,
                    SearchHeight
                )

            ------------------------------------------------
            -- 搜索框放到 CART3R 右边
            --
            -- 165 = 距离整个窗口左边的位置
            ------------------------------------------------

            local TargetX =
                MainFrame.AbsolutePosition.X
                + 165

            local CurrentY =
                SearchRoot.AbsolutePosition.Y

            local ParentX =
                Parent.AbsolutePosition.X

            local ParentY =
                Parent.AbsolutePosition.Y

            ------------------------------------------------
            -- AnchorPoint 修正
            ------------------------------------------------

            local AnchorX =
                SearchRoot.AnchorPoint.X
                * SearchWidth

            local AnchorY =
                SearchRoot.AnchorPoint.Y
                * SearchHeight

            SearchRoot.Position =
                UDim2.fromOffset(
                    TargetX
                    - ParentX
                    + AnchorX,

                    CurrentY
                    - ParentY
                    + AnchorY
                )

        end

    end

end)

local BrandGlowBack
local BrandGlowSoft

--------------------------------------------------------
-- 删除真正穿过 CART3R 的竖线
--------------------------------------------------------

task.defer(function()

    task.wait(0.5)

    if
        not Brand
        or
        not Brand.Parent
    then
        return
    end

    ----------------------------------------------------
    -- CART3R 文字实际屏幕范围
    ----------------------------------------------------

    local BrandX =
        Brand.AbsolutePosition.X

    local BrandY =
        Brand.AbsolutePosition.Y

    local BrandW =
        Brand.AbsoluteSize.X

    local BrandH =
        Brand.AbsoluteSize.Y

    local BrandRight =
        BrandX + BrandW

    local BrandBottom =
        BrandY + BrandH


    ----------------------------------------------------
    -- 检查真正穿过 CART3R 的细竖线
    ----------------------------------------------------

    for _, Object in ipairs(
        MainFrame:GetDescendants()
    ) do

        if
            (
                Object:IsA("Frame")
                or
                Object:IsA("ImageLabel")
            )
            and
            Object ~= Brand
        then

            local X =
                Object.AbsolutePosition.X

            local Y =
                Object.AbsolutePosition.Y

            local W =
                Object.AbsoluteSize.X

            local H =
                Object.AbsoluteSize.Y

            ------------------------------------------------
            -- 必须非常细，才认为是分隔竖线
            ------------------------------------------------

            local IsThinVerticalLine =
                W <= 6
                and
                H >= 25

            ------------------------------------------------
            -- X 范围与 CART3R 相交
            ------------------------------------------------

            local CrossX =
                X <= BrandRight
                and
                X + W >= BrandX

            ------------------------------------------------
            -- Y 范围与 CART3R 相交
            ------------------------------------------------

            local CrossY =
                Y <= BrandBottom
                and
                Y + H >= BrandY

            if
                IsThinVerticalLine
                and
                CrossX
                and
                CrossY
            then

                Object.Visible =
                    false
            end

        end

    end


    ----------------------------------------------------
    -- 再处理可能由 UIStroke 形成的边界线
    ----------------------------------------------------

    for _, Stroke in ipairs(
        MainFrame:GetDescendants()
    ) do

        if Stroke:IsA("UIStroke") then

            local Parent =
                Stroke.Parent

            if
                Parent
                and
                Parent:IsA("GuiObject")
                and
                Parent ~= Brand
                and
                Parent ~= BrandGlowBack
                and
                Parent ~= BrandGlowSoft
            then

                local PX =
                    Parent.AbsolutePosition.X

                local PY =
                    Parent.AbsolutePosition.Y

                local PW =
                    Parent.AbsoluteSize.X

                local PH =
                    Parent.AbsoluteSize.Y

                local RightEdge =
                    PX + PW

                ------------------------------------------------
                -- 父容器右边缘穿过 CART3R
                ------------------------------------------------

                local EdgeCrossBrand =
                    RightEdge >= BrandX
                    and
                    RightEdge <= BrandRight

                local VerticalOverlap =
                    PY <= BrandBottom
                    and
                    PY + PH >= BrandY

                ------------------------------------------------
                -- 排除 CART3R 自己的小元素
                ------------------------------------------------

                local IsLargeContainer =
                    PH >= BrandH * 1.5

                if
                    EdgeCrossBrand
                    and
                    VerticalOverlap
                    and
                    IsLargeContainer
                then

                    Stroke.Enabled =
                        false
                end

            end

        end

    end

end)

--------------------------------------------------------
        -- BRAND SHADOW / GLOW CLONES
        --------------------------------------------------------


        --------------------------------------------------------
        -- 标题渐变
        --------------------------------------------------------

--------------------------------------------------------
-- CART3R 标题多层辉光
--------------------------------------------------------

BrandGlowBack =
    Brand:Clone()

BrandGlowBack.Name =
    "CART3RBrandGlowBack"

BrandGlowBack.TextColor3 =
    Color3.fromRGB(
        255,
        10,
        40
    )

BrandGlowBack.TextTransparency =
    0.58

BrandGlowBack.TextStrokeColor3 =
    Color3.fromRGB(
        255,
        0,
        35
    )

BrandGlowBack.TextStrokeTransparency =
    0.18

BrandGlowBack.ZIndex =
    Brand.ZIndex - 2

BrandGlowBack.Parent =
    MainFrame


--------------------------------------------------------
-- 第二层柔和辉光
--------------------------------------------------------

BrandGlowSoft =
    Brand:Clone()

BrandGlowSoft.Name =
    "CART3RBrandGlowSoft"

BrandGlowSoft.TextColor3 =
    Color3.fromRGB(
        255,
        20,
        55
    )

BrandGlowSoft.TextTransparency =
    0.78

BrandGlowSoft.TextStrokeColor3 =
    Color3.fromRGB(
        255,
        20,
        55
    )

BrandGlowSoft.TextStrokeTransparency =
    0.42

BrandGlowSoft.ZIndex =
    Brand.ZIndex - 1

BrandGlowSoft.Parent =
    MainFrame

        local BrandGradient =
            Instance.new(
                "UIGradient"
            )

        BrandGradient.Name =
            "CART3RBrandGradient"

        BrandGradient.Color =
            ColorSequence.new({

                ColorSequenceKeypoint.new(
                    0,
                    Color3.fromRGB(
                        110,
                        5,
                        18
                    )
                ),

                ColorSequenceKeypoint.new(
                    0.28,
                    Color3.fromRGB(
                        255,
                        25,
                        55
                    )
                ),

                ColorSequenceKeypoint.new(
                    0.5,
                    Color3.fromRGB(
                        255,
                        245,
                        245
                    )
                ),

                ColorSequenceKeypoint.new(
                    0.72,
                    Color3.fromRGB(
                        255,
                        25,
                        55
                    )
                ),

                ColorSequenceKeypoint.new(
                    1,
                    Color3.fromRGB(
                        90,
                        4,
                        14
                    )
                ),
            })

        BrandGradient.Rotation =
            0

        BrandGradient.Parent =
            Brand

        --------------------------------------------------------
        -- 整个 UI 外边框容器
        --------------------------------------------------------

        local GlowFrame =
            Instance.new(
                "Frame"
            )

        GlowFrame.Name =
            "CART3RGlowFrame"

        GlowFrame.BackgroundTransparency =
            1

        GlowFrame.Position =
            UDim2.fromScale(
                0,
                0
            )

        GlowFrame.Size =
            UDim2.fromScale(
                1,
                1
            )

        GlowFrame.ZIndex =
            45

        GlowFrame.Active =
            false

        GlowFrame.Parent =
            MainFrame

--------------------------------------------------------
-- REAL CART3R SOFT GLOW
--------------------------------------------------------

local RealGlowFar
local RealGlowNear

local GlowShadowOK =
    pcall(
        function()

            RealGlowFar =
                Instance.new(
                    "UIShadow"
                )

            RealGlowFar.Name =
                "CART3RGlowFar"

            RealGlowFar.Color =
                Color3.fromRGB(
                    255,
                    0,
                    35
                )

            RealGlowFar.BlurRadius =
                UDim.new(
                    0,
                    32
                )

            RealGlowFar.Spread =
                UDim2.fromOffset(
                    7,
                    7
                )

            RealGlowFar.Offset =
                UDim2.fromOffset(
                    0,
                    0
                )

            RealGlowFar.Transparency =
                0.72

            RealGlowFar.ShowBehindParent =
                true

            RealGlowFar.Parent =
                MainFrame


            RealGlowNear =
                Instance.new(
                    "UIShadow"
                )

            RealGlowNear.Name =
                "CART3RGlowNear"

            RealGlowNear.Color =
                Color3.fromRGB(
                    255,
                    20,
                    55
                )

            RealGlowNear.BlurRadius =
                UDim.new(
                    0,
                    15
                )

            RealGlowNear.Spread =
                UDim2.fromOffset(
                    3,
                    3
                )

            RealGlowNear.Offset =
                UDim2.fromOffset(
                    0,
                    0
                )

            RealGlowNear.Transparency =
                0.40

            RealGlowNear.ShowBehindParent =
                true

            RealGlowNear.Parent =
                MainFrame
        end
    )

if
    GlowShadowOK
    and
    RealGlowFar
    and
    RealGlowNear
then

    CTX.TweenService:
        Create(
            RealGlowFar,
            TweenInfo.new(
                1.8,
                Enum.EasingStyle.Sine,
                Enum.EasingDirection.InOut,
                -1,
                true
            ),
            {
                Transparency = 0.82,

                BlurRadius =
                    UDim.new(
                        0,
                        38
                    ),
            }
        ):
        Play()

    CTX.TweenService:
        Create(
            RealGlowNear,
            TweenInfo.new(
                1.8,
                Enum.EasingStyle.Sine,
                Enum.EasingDirection.InOut,
                -1,
                true
            ),
            {
                Transparency = 0.55,

                BlurRadius =
                    UDim.new(
                        0,
                        21
                    ),
            }
        ):
        Play()
end

        --------------------------------------------------------
        -- 圆角跟主 UI 一致
        --------------------------------------------------------

        local GlowCorner =
            Instance.new(
                "UICorner"
            )

        GlowCorner.CornerRadius =
    UDim.new(
        0,
        13
    )

        GlowCorner.Parent =
            GlowFrame

        --------------------------------------------------------
        -- 外层柔光
        --------------------------------------------------------

        local OuterGlow =
            Instance.new(
                "UIStroke"
            )

        OuterGlow.Name =
            "CART3ROuterGlow"

        OuterGlow.ApplyStrokeMode =
            Enum.ApplyStrokeMode.Border

        OuterGlow.LineJoinMode =
            Enum.LineJoinMode.Round

        OuterGlow.Color =
            Color3.fromRGB(
                255,
                15,
                45
            )

        OuterGlow.Thickness =
    0.9

OuterGlow.Transparency =
    0.18

        OuterGlow.Parent =
            GlowFrame

        --------------------------------------------------------
        -- 内层亮边
        --------------------------------------------------------

        local InnerGlow =
            Instance.new(
                "UIStroke"
            )

        InnerGlow.Name =
            "CART3RInnerGlow"

        InnerGlow.ApplyStrokeMode =
            Enum.ApplyStrokeMode.Border

        InnerGlow.LineJoinMode =
            Enum.LineJoinMode.Round

        InnerGlow.Color =
            Color3.fromRGB(
                255,
                45,
                65
            )

        InnerGlow.Thickness =
    0.8

InnerGlow.Transparency =
    0.25

        InnerGlow.Parent =
            GlowFrame
            
            InnerGlow.Enabled =
    false

--------------------------------------------------------
        -- ADVANCED MULTI LAYER GLOW
        --------------------------------------------------------

        local GlowLayers =
            {}

        local GlowConfigs = {}

        for Index,
            Config
        in ipairs(
            GlowConfigs
        ) do

            local Layer =
                Instance.new(
                    "Frame"
                )

            Layer.Name =
                "CART3RGlowLayer_"
                ..
                tostring(
                    Index
                )

            Layer.AnchorPoint =
                Vector2.new(
                    0.5,
                    0.5
                )

            Layer.Position =
                UDim2.fromScale(
                    0.5,
                    0.5
                )

            Layer.Size =
                UDim2.new(
                    1,
                    Config.Expand * 2,
                    1,
                    Config.Expand * 2
                )

            Layer.BackgroundTransparency =
                1

            Layer.ZIndex =
                40 - Index

            Layer.Active =
                false

            Layer.Parent =
                MainFrame

            local LayerCorner =
                Instance.new(
                    "UICorner"
                )

            LayerCorner.CornerRadius =
                UDim.new(
                    0,
                    10 + Config.Expand
                )

            LayerCorner.Parent =
                Layer

            local LayerStroke =
                Instance.new(
                    "UIStroke"
                )

            LayerStroke.Name =
                "GlowStroke"

            LayerStroke.ApplyStrokeMode =
                Enum.ApplyStrokeMode.Border

            LayerStroke.LineJoinMode =
                Enum.LineJoinMode.Round

            LayerStroke.Color =
                Color3.fromRGB(
                    255,
                    20,
                    45
                )

            LayerStroke.Thickness =
                Config.Thickness

            LayerStroke.Transparency =
                Config.Transparency

            LayerStroke.Parent =
                Layer

            table.insert(
                GlowLayers,
                {
                    Frame = Layer,
                    Stroke = LayerStroke,
                    BaseTransparency =
                        Config.Transparency,

                    BaseThickness =
                        Config.Thickness,

                    Index =
                        Index,
                }
            )
        end

        --------------------------------------------------------
        -- CORNER ACCENT GLOWS
        --------------------------------------------------------

        local CornerGlows =
            {}

        local CornerPositions = {

            UDim2.new(
                0,
                -4,
                0,
                -4
            ),

            UDim2.new(
                1,
                4,
                0,
                -4
            ),

            UDim2.new(
                0,
                -4,
                1,
                4
            ),

            UDim2.new(
                1,
                4,
                1,
                4
            ),
        }

        for Index,
            Position
        in ipairs(
            CornerPositions
        ) do

            local Dot =
                Instance.new(
                    "Frame"
                )

            Dot.Name =
                "CART3RCornerGlow_"
                ..
                tostring(
                    Index
                )

            Dot.AnchorPoint =
                Vector2.new(
                    0.5,
                    0.5
                )

            Dot.Position =
                Position

            Dot.Size =
                UDim2.fromOffset(
                    10,
                    10
                )

            Dot.BackgroundColor3 =
                Color3.fromRGB(
                    255,
                    25,
                    50
                )

            Dot.BackgroundTransparency =
                0.4

            Dot.BorderSizePixel =
                0

            Dot.ZIndex =
                48

            Dot.Parent =
                MainFrame

            local Corner =
                Instance.new(
                    "UICorner"
                )

            Corner.CornerRadius =
                UDim.new(
                    1,
                    0
                )

            Corner.Parent =
                Dot

            table.insert(
                CornerGlows,
                Dot
            )
        end

        --------------------------------------------------------
        -- 顶部细微暗红复合效果
        --------------------------------------------------------

        local TopGlow =
            Instance.new(
                "Frame"
            )

        TopGlow.Name =
            "CART3RTopGlow"

        TopGlow.AnchorPoint =
            Vector2.new(
                0.5,
                0
            )

        TopGlow.Position =
            UDim2.new(
                0.5,
                0,
                0,
                1
            )

        TopGlow.Size =
            UDim2.new(
                0.94,
                0,
                0,
                1
            )

        TopGlow.BorderSizePixel =
            0

        TopGlow.BackgroundColor3 =
            Color3.fromRGB(
                255,
                20,
                45
            )

        TopGlow.BackgroundTransparency =
            0.78

        TopGlow.ZIndex =
            46

        TopGlow.Parent =
            MainFrame

        local TopGradient =
            Instance.new(
                "UIGradient"
            )

        TopGradient.Color =
            ColorSequence.new({

                ColorSequenceKeypoint.new(
                    0,
                    Color3.fromRGB(
                        40,
                        0,
                        5
                    )
                ),

                ColorSequenceKeypoint.new(
                    0.35,
                    Color3.fromRGB(
                        220,
                        10,
                        35
                    )
                ),

                ColorSequenceKeypoint.new(
                    0.5,
                    Color3.fromRGB(
                        255,
                        120,
                        130
                    )
                ),

                ColorSequenceKeypoint.new(
                    0.65,
                    Color3.fromRGB(
                        220,
                        10,
                        35
                    )
                ),

                ColorSequenceKeypoint.new(
                    1,
                    Color3.fromRGB(
                        40,
                        0,
                        5
                    )
                ),
            })

        TopGradient.Parent =
            TopGlow

        --------------------------------------------------------
        -- 循环动画
        --------------------------------------------------------

        task.spawn(
            function()

                local Phase =
                    0

                while
                    not CTX.Unloaded
                    and
                    MainFrame
                    and
                    MainFrame.Parent
                do

                    local Delta =
                        RunService.RenderStepped:
                            Wait()

                    Phase +=
                        Delta

                    ------------------------------------------------
                    -- 0 ~ 1 呼吸
                    ------------------------------------------------

                    local Pulse =
                        (
                            math.sin(
                                Phase
                                *
                                2.2
                            )
                            +
                            1
                        )
                        *
                        0.5

                    ------------------------------------------------
                    -- 红色辉光循环
                    ------------------------------------------------

                    local R =
                        205
                        +
                        math.floor(
                            50
                            *
                            Pulse
                        )

                    local G =
                        10
                        +
                        math.floor(
                            40
                            *
                            Pulse
                        )

                    local B =
                        25
                        +
                        math.floor(
                            45
                            *
                            Pulse
                        )

                    local GlowColor =
                        Color3.fromRGB(
                            R,
                            G,
                            B
                        )

------------------------------------------------
                    -- 多层外部辉光动画
                    ------------------------------------------------

                    for _,
                        LayerData
                    in ipairs(
                        GlowLayers
                    ) do

                        local LayerPhase =
                            Phase
                            *
                            2
                            -
                            (
                                LayerData.Index
                                *
                                0.55
                            )

                        local LayerPulse =
                            (
                                math.sin(
                                    LayerPhase
                                )
                                +
                                1
                            )
                            *
                            0.5

                        LayerData.Stroke.Color =
                            Color3.fromRGB(
                                210
                                +
                                math.floor(
                                    45
                                    *
                                    LayerPulse
                                ),

                                8
                                +
                                math.floor(
                                    45
                                    *
                                    LayerPulse
                                ),

                                25
                                +
                                math.floor(
                                    50
                                    *
                                    LayerPulse
                                )
                            )

                        LayerData.Stroke.Transparency =
                            math.clamp(
                                LayerData.BaseTransparency
                                -
                                (
                                    0.18
                                    *
                                    LayerPulse
                                ),

                                0.08,
                                0.92
                            )

                        LayerData.Stroke.Thickness =
    LayerData.BaseThickness
                    end

                    ------------------------------------------------
                    -- 四角脉冲亮点
                    ------------------------------------------------

                    for Index,
                        Dot
                    in ipairs(
                        CornerGlows
                    ) do

                        local DotPulse =
                            (
                                math.sin(
                                    Phase
                                    *
                                    3
                                    +
                                    Index
                                )
                                +
                                1
                            )
                            *
                            0.5

                        Dot.BackgroundColor3 =
                            Color3.fromRGB(
                                225
                                +
                                math.floor(
                                    30
                                    *
                                    DotPulse
                                ),

                                12
                                +
                                math.floor(
                                    45
                                    *
                                    DotPulse
                                ),

                                30
                                +
                                math.floor(
                                    55
                                    *
                                    DotPulse
                                )
                            )

                        Dot.BackgroundTransparency =
                            0.18
                            +
                            (
                                0.5
                                *
                                (
                                    1
                                    -
                                    DotPulse
                                )
                            )

                        local DotSize =
                            7
                            +
                            (
                                DotPulse
                                *
                                7
                            )

                        Dot.Size =
                            UDim2.fromOffset(
                                DotSize,
                                DotSize
                            )
                    end

                    ------------------------------------------------
                    -- 标题辉光
                    ------------------------------------------------

                    Brand.TextStrokeColor3 =
                        GlowColor

                    Brand.TextStrokeTransparency =
                        0.08
                        +
                        (
                            0.38
                            *
                            (
                                1
                                -
                                Pulse
                            )
                        )

BrandGlowBack.TextTransparency =
                        0.48
                        +
                        (
                            0.3
                            *
                            (
                                1
                                -
                                Pulse
                            )
                        )

                    BrandGlowBack.TextStrokeColor3 =
                        GlowColor

                    BrandGlowSoft.TextTransparency =
                        0.72
                        +
                        (
                            0.18
                            *
                            (
                                1
                                -
                                Pulse
                            )
                        )

                    BrandGlowSoft.TextStrokeColor3 =
                        GlowColor

                    ------------------------------------------------
                    -- 标题内部扫光
                    ------------------------------------------------

                    local Sweep =
                        (
                            Phase
                            *
                            0.42
                        )
                        %
                        2

                    Sweep -=
                        1

                    BrandGradient.Offset =
                        Vector2.new(
                            Sweep,
                            0
                        )

                    ------------------------------------------------
                    -- UI 外层辉光
                    ------------------------------------------------

                    OuterGlow.Color =
                        GlowColor

                    OuterGlow.Transparency =
    0.62
    +
    (
        0.18
        *
        (
            1
            -
            Pulse
        )
    )

                    OuterGlow.Thickness =
    1.8

                    ------------------------------------------------
                    -- UI 内层亮边
                    ------------------------------------------------

                    InnerGlow.Color =
                        Color3.fromRGB(
                            230
                            +
                            math.floor(
                                25
                                *
                                Pulse
                            ),

                            20
                            +
                            math.floor(
                                50
                                *
                                Pulse
                            ),

                            35
                            +
                            math.floor(
                                45
                                *
                                Pulse
                            )
                        )

                    InnerGlow.Transparency =
    0.22
    +
    (
        0.16
        *
        (
            1
            -
            Pulse
        )
    )

                    ------------------------------------------------
                    -- 上方柔和流光
                    ------------------------------------------------

                    TopGlow.BackgroundTransparency =
                        0.40
                        +
                        (
                            0.35
                            *
                            (
                                1
                                -
                                Pulse
                            )
                        )

                    TopGradient.Offset =
                        Vector2.new(
                            Sweep,
                            0
                        )
                end
            end
        )

        CTX.CART3RBrand =
            Brand

        CTX.CART3RGlowFrame =
            GlowFrame

        CTX.CART3ROuterGlow =
            OuterGlow

        CTX.CART3RInnerGlow =
            InnerGlow

        print(
            "[CART3R] Fixed UI glow ready"
        )
    end
)

--============================================================
-- TABS
--============================================================

CART3R_Module(
    "TABS",

    function()

        local Window =
            CTX.Window

        CTX.Tabs = {

            Home =
                Window:AddTab({
                    Name = "主页",
                    Icon = "house",
                    Tooltip = "主页",
                    Order = 1,
                }),

            Player =
                Window:AddTab({
                    Name = "玩家",
                    Icon = "user",
                    Tooltip = "玩家",
                    Order = 2,
                }),

            Aim =
                Window:AddTab({
                    Name = "自瞄",
                    Icon = "crosshair",
                    Tooltip = "自瞄",
                    Order = 3,
                }),

            Visual =
                Window:AddTab({
                    Name = "视觉",
                    Icon = "eye",
                    Tooltip = "视觉",
                    Order = 4,
                }),

            World =
                Window:AddTab({
                    Name = "世界",
                    Icon = "globe",
                    Tooltip = "世界",
                    Order = 5,
                }),

            Emotes =
    Window:AddTab({
        Name = "动作",
        Icon = "person-standing",
        Tooltip = "动作 / 动作包 / 收藏",
        Order = 6,
    }),

Music =
    Window:AddTab({
        Name = "音乐",
        Icon = "music",
        Tooltip = "音乐播放器",
        Order = 7,
    }),

Entertainment =
    Window:AddTab({
        Name = "娱乐",
        Icon = "sparkles",
        Tooltip = "娱乐 / 召唤 / 特效",
        Order = 8,
    }),

Misc =
    Window:AddTab({
        Name = "其他",
        Icon = "package",
        Tooltip = "其他",
        Order = 9,
    }),

Settings =
    Window:AddTab({
        Name = "设置",
        Icon = "settings",
        Tooltip = "设置",
        Order = 10,
    }),
        }

        CTX.TabOrder = {
    CTX.Tabs.Home,
    CTX.Tabs.Player,
    CTX.Tabs.Aim,
    CTX.Tabs.Visual,
    CTX.Tabs.World,
    CTX.Tabs.Emotes,
    CTX.Tabs.Music,
    CTX.Tabs.Entertainment,
    CTX.Tabs.Misc,
    CTX.Tabs.Settings,
}

        --------------------------------------------------------
        -- TAB ICON ANIMATION
        --------------------------------------------------------

        task.spawn(
            function()

                local LastActiveTab =
                    nil

                local Library =
                    CTX.Library

                local TweenService =
                    CTX.TweenService

                while
                    not Library.Unloaded
                    and
                    not CTX.Unloaded
                do

                    local Active =
                        Library.ActiveTab

                    if
                        Active ~= LastActiveTab
                    then

                        LastActiveTab =
                            Active

                        if
                            Active
                            and
                            type(
                                Library.TabButtons
                            )
                            ==
                            "table"
                        then

                            pcall(
                                function()

                                    local Index =
                                        nil

                                    for i,
                                        TabObject
                                    in ipairs(
                                        CTX.TabOrder
                                    ) do

                                        if
                                            TabObject
                                            ==
                                            Active
                                        then

                                            Index =
                                                i

                                            break
                                        end
                                    end

                                    if not Index then
                                        return
                                    end

                                    local Entry =
                                        Library.TabButtons[
                                            Index
                                        ]

                                    if
                                        type(Entry)
                                        ~= "table"
                                    then

                                        return
                                    end

                                    local IconObject =
                                        Entry.Icon

                                    if
                                        typeof(
                                            IconObject
                                        )
                                        ~= "Instance"
                                        or
                                        not IconObject:
                                            IsA(
                                                "GuiObject"
                                            )
                                    then

                                        return
                                    end

                                    IconObject.Rotation =
                                        0

                                    local Tween =
                                        TweenService:
                                            Create(
                                                IconObject,

                                                TweenInfo.new(
                                                    0.34,
                                                    Enum.EasingStyle.Back,
                                                    Enum.EasingDirection.Out
                                                ),

                                                {
                                                    Rotation =
                                                        360,
                                                }
                                            )

                                    Tween:Play()

                                    task.delay(
                                        0.36,

                                        function()

                                            pcall(
                                                function()

                                                    if
                                                        IconObject
                                                        and
                                                        IconObject.Parent
                                                    then

                                                        IconObject.Rotation =
                                                            0
                                                    end
                                                end
                                            )
                                        end
                                    )
                                end
                            )
                        end
                    end

                    task.wait(
                        0.08
                    )
                end
            end
        )
    end
)

--============================================================
-- HOME UI
--============================================================

CART3R_Module(
    "HOME UI",

    function()

        local Tabs =
            CTX.Tabs

        local Players =
            CTX.Players

        local LocalPlayer =
            CTX.LocalPlayer

        local HomeLeft =
            Tabs.Home:
                AddGroupbox({
                    Side = "Left",
                    Name = "欢迎回来",
                    Description = "PROFILE",
                    IconName = "house",
                })

        local HomeRight =
            Tabs.Home:
                AddGroupbox({
                    Side = "Right",
                    Name = "当前会话",
                    Description = "SESSION",
                    IconName = "chart-no-axes-combined",
                })

        CTX.HomeLeft =
            HomeLeft

        CTX.HomeRight =
            HomeRight

        --------------------------------------------------------
        -- PROFILE
        --------------------------------------------------------

        HomeLeft:AddImage(
    "LocalPlayerHeadshot",
    {

        Image =
            (
                "rbxthumb://type=AvatarHeadShot&id=%d&w=420&h=420"
            ):format(
                LocalPlayer.UserId
            ),

        Height =
    CTX.IsMobile
    and
    125
    or
    140,

        BackgroundTransparency =
            1,

        ScaleType =
            Enum.ScaleType.Crop,
    }
)

--------------------------------------------------------
        -- LOCAL PLAYER FULL BODY 3D PREVIEW
        --------------------------------------------------------

        local HomeAvatarCard =
            Instance.new(
                "Frame"
            )

        HomeAvatarCard.Name =
            "CART3R_HomeAvatarCard"

        HomeAvatarCard.Size =
            UDim2.new(
                1,
                0,
                0,
                CTX.IsMobile
                and
                220
                or
                250
            )

        HomeAvatarCard.BackgroundColor3 =
            Color3.fromRGB(
                7,
                7,
                9
            )

HomeAvatarCard.BackgroundTransparency =
            0

        HomeAvatarCard.BorderSizePixel =
            0

        local HomeAvatarCorner =
            Instance.new(
                "UICorner"
            )

        HomeAvatarCorner.CornerRadius =
            UDim.new(
                0,
                8
            )

        HomeAvatarCorner.Parent =
            HomeAvatarCard

        --------------------------------------------------------
        -- 边框
        --------------------------------------------------------

        local HomeAvatarStroke =
            Instance.new(
                "UIStroke"
            )

        HomeAvatarStroke.Name =
            "CART3R_HomeAvatarStroke"

        HomeAvatarStroke.Color =
            CTX.C.AccentBright

        HomeAvatarStroke.Thickness =
            1.25

        HomeAvatarStroke.Transparency =
            0.18

        HomeAvatarStroke.Parent =
            HomeAvatarCard

        --------------------------------------------------------
        -- 标题
        --------------------------------------------------------

        local HomeAvatarTitle =
            Instance.new(
                "TextLabel"
            )

        HomeAvatarTitle.BackgroundTransparency =
            1

        HomeAvatarTitle.Position =
            UDim2.fromOffset(
                10,
                5
            )

        HomeAvatarTitle.Size =
            UDim2.new(
                1,
                -20,
                0,
                22
            )

        HomeAvatarTitle.Font =
            Enum.Font.GothamSemibold

        HomeAvatarTitle.TextSize =
            12

        HomeAvatarTitle.TextXAlignment =
            Enum.TextXAlignment.Left

        HomeAvatarTitle.TextColor3 =
            CTX.C.Font

        HomeAvatarTitle.Text =
            "我的角色 · 拖动旋转"

        HomeAvatarTitle.Parent =
            HomeAvatarCard

        --------------------------------------------------------
        -- Viewport
        --------------------------------------------------------

        local HomeAvatarViewport =
            Instance.new(
                "ViewportFrame"
            )

        HomeAvatarViewport.Name =
            "CART3R_HomeAvatarViewport"

        HomeAvatarViewport.Position =
            UDim2.fromOffset(
                7,
                30
            )

        HomeAvatarViewport.Size =
            UDim2.new(
                1,
                -14,
                1,
                -37
            )

        HomeAvatarViewport.BackgroundColor3 =
    Color3.fromRGB(
        22,
        7,
        11
    )

HomeAvatarViewport.BackgroundTransparency =
    0.08

HomeAvatarViewport.BorderSizePixel =
    0

HomeAvatarViewport.Ambient =
    Color3.fromRGB(
        235,
        205,
        210
    )

HomeAvatarViewport.LightColor =
    Color3.fromRGB(
        255,
        255,
        255
    )

HomeAvatarViewport.LightDirection =
    Vector3.new(
        -0.8,
        -1,
        -0.6
    )

        HomeAvatarViewport.Parent =
            HomeAvatarCard

        local HomeViewportCorner =
            Instance.new(
                "UICorner"
            )

        HomeViewportCorner.CornerRadius =
            UDim.new(
                0,
                7
            )

        HomeViewportCorner.Parent =
            HomeAvatarViewport

        --------------------------------------------------------
        -- WorldModel
        --------------------------------------------------------

        local HomeAvatarWorld =
            Instance.new(
                "WorldModel"
            )

        HomeAvatarWorld.Name =
            "HomeAvatarWorld"

        HomeAvatarWorld.Parent =
            HomeAvatarViewport

        --------------------------------------------------------
        -- Camera
        --------------------------------------------------------

        local HomeAvatarCamera =
            Instance.new(
                "Camera"
            )

        HomeAvatarCamera.Name =
            "HomeAvatarCamera"

        HomeAvatarCamera.FieldOfView =
            28

        HomeAvatarCamera.Parent =
            HomeAvatarViewport

        HomeAvatarViewport.CurrentCamera =
            HomeAvatarCamera

        --------------------------------------------------------
        -- 状态
        --------------------------------------------------------

        local HomeAvatarState = {

            Model =
                nil,

            Yaw =
                math.rad(
                    10
                ),

            LastCharacter =
                nil,
        }

        --------------------------------------------------------
        -- 清理模型
        --------------------------------------------------------

        local function ClearHomeAvatar()

            if
                HomeAvatarState.Model
            then

                pcall(
                    function()

                        HomeAvatarState.Model:
                            Destroy()

                    end
                )

                HomeAvatarState.Model =
                    nil
            end

            for _,
                Object
            in ipairs(
                HomeAvatarWorld:
                    GetChildren()
            ) do

                pcall(
                    function()

                        Object:
                            Destroy()

                    end
                )
            end
        end

        --------------------------------------------------------
        -- 刷新自己的角色
        --------------------------------------------------------

        local function RefreshHomeAvatar()

            local Character =
                LocalPlayer.Character

            if not Character then

                HomeAvatarTitle.Text =
                    "我的角色 · 等待角色加载"

                return
            end

            if
                Character
                ==
                HomeAvatarState.LastCharacter
                and
                HomeAvatarState.Model
                and
                HomeAvatarState.Model.Parent
            then

                return
            end

            HomeAvatarState.LastCharacter =
                Character

            ClearHomeAvatar()

            local OldArchivable =
                Character.Archivable

            Character.Archivable =
                true

            local Success,
                Clone =
                pcall(
                    function()

                        return Character:
                            Clone()

                    end
                )

            Character.Archivable =
                OldArchivable

            if
                not Success
                or
                not Clone
            then

                HomeAvatarTitle.Text =
                    "我的角色 · 模型加载失败"

                return
            end

            ----------------------------------------------------
            -- 清除脚本并固定身体
            ----------------------------------------------------

            for _,
                Object
            in ipairs(
                Clone:
                    GetDescendants()
            ) do

                if
    Object:IsA(
        "Script"
    )
    or
    Object:IsA(
        "LocalScript"
    )
then

    Object:
        Destroy()

elseif
    Object:IsA(
        "BasePart"
    )
then

    Object.Anchored =
        true

    Object.CanCollide =
        false

    Object.CanTouch =
        false

    Object.CanQuery =
        false

    Object.CastShadow =
        false

    ------------------------------------------------
-- 保留角色原本的透明度
-- 修复 R6 / 旧式配件出现白色方块
------------------------------------------------

Object.LocalTransparencyModifier =
    0

-- 不要再写：
-- Object.Transparency = 0
--
-- R6 和部分旧式 Accessory 中，
-- 有一些零件本来就应该保持透明。

                    Object.CanQuery =
                        false

                    Object.CastShadow =
                        false
                end
            end

            Clone.Name =
                "CART3R_HomeCharacter"

            Clone.Parent =
                HomeAvatarWorld

            HomeAvatarState.Model =
                Clone

            ----------------------------------------------------
            -- 全身居中
            ----------------------------------------------------

            pcall(
                function()

                    Clone:
                        PivotTo(
                            CFrame.new(
                                0,
                                0,
                                0
                            )
                        )

                    local BoxCF,
                        BoxSize =
                        Clone:
                            GetBoundingBox()

                    local Center =
                        BoxCF.Position

                    local Height =
                        math.max(
                            BoxSize.Y,
                            4.5
                        )

                    local Width =
                        math.max(
                            BoxSize.X,
                            BoxSize.Z,
                            2
                        )

                    ------------------------------------------------
                    -- 根据全身尺寸自动调整镜头
                    ------------------------------------------------

                    local Distance =
    math.max(
        Height * 1.38,
        Width * 2.25,
        6.4
    )

                    HomeAvatarCamera.CFrame =
                        CFrame.lookAt(

                            Center
                            +
                            Vector3.new(
                                0,
                                Height * 0.03,
                                Distance
                            ),

                            Center
                            +
                            Vector3.new(
                                0,
                                Height * 0.03,
                                0
                            )
                        )

                    ------------------------------------------------
                    -- 初始稍微旋转
                    ------------------------------------------------

                    Clone:
                        PivotTo(
                            CFrame.new(
                                0,
                                0,
                                0
                            )
                            *
                            CFrame.Angles(
                                0,
                                HomeAvatarState.Yaw,
                                0
                            )
                        )

                end
            )

            HomeAvatarTitle.Text =
                "我的角色 · "
                ..
                LocalPlayer.DisplayName
                ..
                " · 拖动旋转"
        end

        --------------------------------------------------------
        -- 手机/鼠标拖动旋转
        --------------------------------------------------------

        local HomeAvatarDragging =
            false

        local HomeAvatarLastX =
            0

        HomeAvatarViewport.InputBegan:
            Connect(
                function(Input)

                    if
                        Input.UserInputType
                        ==
                        Enum.UserInputType.MouseButton1
                        or
                        Input.UserInputType
                        ==
                        Enum.UserInputType.Touch
                    then

                        HomeAvatarDragging =
                            true

                        HomeAvatarLastX =
                            Input.Position.X
                    end
                end
            )

        HomeAvatarViewport.InputEnded:
            Connect(
                function(Input)

                    if
                        Input.UserInputType
                        ==
                        Enum.UserInputType.MouseButton1
                        or
                        Input.UserInputType
                        ==
                        Enum.UserInputType.Touch
                    then

                        HomeAvatarDragging =
                            false
                    end
                end
            )

        CTX.HomeAvatarInputChangedConnection =
    CTX.UserInputService.InputChanged:
        Connect(
                function(Input)

                    if
                        not HomeAvatarDragging
                    then

                        return
                    end

                    if
                        Input.UserInputType
                        ~=
                        Enum.UserInputType.MouseMovement
                        and
                        Input.UserInputType
                        ~=
                        Enum.UserInputType.Touch
                    then

                        return
                    end

                    local DeltaX =
                        Input.Position.X
                        -
                        HomeAvatarLastX

                    HomeAvatarLastX =
                        Input.Position.X

                    HomeAvatarState.Yaw +=
                        DeltaX
                        *
                        0.012

                    if
                        HomeAvatarState.Model
                        and
                        HomeAvatarState.Model.Parent
                    then

                        pcall(
                            function()

                                HomeAvatarState.Model:
                                    PivotTo(

                                        CFrame.new(
                                            0,
                                            0,
                                            0
                                        )

                                        *

                                        CFrame.Angles(
                                            0,
                                            HomeAvatarState.Yaw,
                                            0
                                        )
                                    )

                            end
                        )
                    end
                end
            )

        --------------------------------------------------------
        -- 放到主页头像下面
        --------------------------------------------------------

        HomeLeft:AddUIPassthrough(
            "HomePlayer3D",
            {

                Instance =
                    HomeAvatarCard,

                Height =
                    CTX.IsMobile
                    and
                    220
                    or
                    250,
            }
        )

        --------------------------------------------------------
        -- 自动刷新
        -- 玩家死亡重生后自动换新模型
        --------------------------------------------------------

        task.spawn(
            function()

                while
                    not CTX.Unloaded
                do

                    pcall(
                        RefreshHomeAvatar
                    )

                    task.wait(
                        0.5
                    )
                end
            end
        )

        HomeLeft:AddLabel({
            Text = LocalPlayer.DisplayName,
            Size = 18,
        })

        HomeLeft:AddLabel(
            "@"
            ..
            LocalPlayer.Name
        )

        HomeLeft:AddLabel(
            "UserId："
            ..
            tostring(
                LocalPlayer.UserId
            )
        )

        HomeLeft:AddLabel(
            "账号年龄："
            ..
            tostring(
                LocalPlayer.AccountAge
            )
            ..
            " 天"
        )

        HomeLeft:AddDivider(
            "快捷入口"
        )

        local VisualQuickButton =
            HomeLeft:
                AddButton({
                    Text = "视觉",
                    Icon = "eye",

                    Func =
                        function()

                            pcall(
                                function()

                                    Tabs.Visual:
                                        Show()

                                end
                            )
                        end,
                })

        VisualQuickButton:
            AddButton({
                Text = "设置",
                Icon = "settings",

                Func =
                    function()

                        pcall(
                            function()

                                Tabs.Settings:
                                    Show()

                            end
                        )
                    end,
            })

        --------------------------------------------------------
        -- CORE
        --------------------------------------------------------

        HomeLeft:AddDivider(
            "核心控制"
        )

        HomeLeft:AddToggle(
            "CrimsonMaster",
            {
                Text = "主开关",
                Default = false,
            }
        )

        HomeLeft:AddToggle(
            "CrimsonAuto",
            {
                Text = "自动模式",
                Default = false,
            }
        )

        HomeLeft:AddSlider(
            "CrimsonPower",
            {
                Text = "强度",
                Default = 50,
                Min = 0,
                Max = 100,
                Rounding = 0,
                Suffix = "%",
            }
        )

        HomeLeft:AddDropdown(
            "CrimsonMode",
            {

                Values = {
                    "标准",
                    "快速",
                    "高级",
                },

                Default = 1,
                Multi = false,
                Text = "模式",
            }
        )

        --------------------------------------------------------
        -- SESSION
        --------------------------------------------------------

        HomeRight:AddImage(
            "CurrentGameIcon",
            {

                Image =
                    CTX.GameIcon,

                Height =
                    CTX.IsMobile
                    and
                    105
                    or
                    125,

                BackgroundTransparency =
                    1,

                ScaleType =
                    Enum.ScaleType.Fit,
            }
        )

        HomeRight:AddLabel({
            Text = CTX.GameName,
            DoesWrap = true,
            Size = 17,
        })

        CTX.RuntimeLabel =
            HomeRight:
                AddLabel(
                    "脚本运行时间：00:00:00"
                )

        CTX.PlayerCountLabel =
            HomeRight:
                AddLabel(
                    "服务器人数："
                    ..
                    tostring(
                        #Players:GetPlayers()
                    )
                    ..
                    " / "
                    ..
                    tostring(
                        Players.MaxPlayers
                    )
                )

        CTX.LocalTimeLabel =
            HomeRight:
                AddLabel(
                    "本地时间：--:--:--"
                )

        HomeRight:AddLabel(
            "PlaceId："
            ..
            tostring(
                game.PlaceId
            )
        )

        local ShortJobId =
            tostring(
                game.JobId
            )

        if
            #ShortJobId > 18
        then

            ShortJobId =
                ShortJobId:
                    sub(
                        1,
                        18
                    )
                ..
                "..."
        end

        HomeRight:AddLabel(
            "JobId："
            ..
            ShortJobId
        )

        HomeRight:AddDivider(
            "状态"
        )

        HomeRight:AddLabel(
            "核心：OBSIDIAN"
        )

        HomeRight:AddLabel(
            "主题：CRIMSON V8"
        )

        HomeRight:AddLabel(
            CTX.IsMobile
            and
            "设备：移动端"
            or
            "设备：桌面端"
        )

        HomeRight:AddButton({
            Text = "测试通知",
            Icon = "bell",

            Func =
                function()

                    CTX.Notify(
                        "CART3R",
                        "CRIMSON V8 UI 正常运行",
                        "check",
                        3
                    )
                end,
        })

        HomeRight:AddButton({
            Text = "重新锁定纯图标侧栏",
            Icon = "panel-left-close",

            Func =
                function()

                    pcall(
                        function()

                            CTX.Window:
                                SetCompact(
                                    true
                                )

                            CTX.Window:
                                SetSidebarWidth(
                                    54
                                )
                        end
                    )
                end,
        })

        --------------------------------------------------------
        -- SESSION LOOP
        --------------------------------------------------------

        task.spawn(
            function()

                while
                    not CTX.Library.Unloaded
                    and
                    not CTX.Unloaded
                do

                    pcall(
                        function()

                            CTX.RuntimeLabel:
                                SetText(
                                    "脚本运行时间："
                                    ..
                                    CTX.FormatRuntime(
                                        os.clock()
                                        -
                                        CTX.SessionStartedAt
                                    )
                                )

                            CTX.PlayerCountLabel:
                                SetText(
                                    "服务器人数："
                                    ..
                                    tostring(
                                        #Players:
                                            GetPlayers()
                                    )
                                    ..
                                    " / "
                                    ..
                                    tostring(
                                        Players.MaxPlayers
                                    )
                                )

                            local ClockText =
                                "--:--:--"

                            pcall(
                                function()

                                    ClockText =
                                        DateTime.now():
                                            FormatLocalTime(
                                                "HH:mm:ss",
                                                "en-us"
                                            )
                                end
                            )

                            CTX.LocalTimeLabel:
                                SetText(
                                    "本地时间："
                                    ..
                                    ClockText
                                )
                        end
                    )

                    task.wait(
                        1
                    )
                end
            end
        )
    end
)

--============================================================
-- PLAYER UI
--============================================================

CART3R_Module(
    "PLAYER UI",

    function()

        local Tabs =
            CTX.Tabs

        local Players =
            CTX.Players

        local LocalPlayer =
            CTX.LocalPlayer

        local PlayerLeft =
            Tabs.Player:
                AddGroupbox({
                    Side = "Left",
                    Name = "角色",
                    Description = "PLAYER",
                    IconName = "user",
                })

        local PlayerRight =
            Tabs.Player:
                AddGroupbox({
                    Side = "Right",
                    Name = "移动",
                    Description = "MOVEMENT",
                    IconName = "move",
                })

        CTX.PlayerLeft =
            PlayerLeft

        CTX.PlayerRight =
            PlayerRight

        PlayerLeft:AddToggle(
            "PlayerEnabled",
            {
                Text = "启用玩家模块",
                Default = false,
            }
        )

        PlayerLeft:AddDivider()

        PlayerLeft:AddDropdown(
            "PlayerTarget",
            {

                Values = {
                    "所有人",
                },

                Default = "所有人",
                Multi = false,
                Searchable = true,
                Text = "目标玩家",
            }
        )

--------------------------------------------------------
        -- SELECTED PLAYER 3D PREVIEW
        --------------------------------------------------------

        local AvatarCard =
            Instance.new(
                "Frame"
            )

        AvatarCard.Name =
            "CART3R_PlayerAvatarCard"

        AvatarCard.Size =
            UDim2.new(
                1,
                0,
                0,
                260
            )

        AvatarCard.BackgroundColor3 =
            Color3.fromRGB(
                8,
                8,
                10
            )

AvatarCard.BackgroundTransparency =
            0

        AvatarCard.BorderSizePixel =
            0

        local AvatarCorner =
            Instance.new(
                "UICorner"
            )

        AvatarCorner.CornerRadius =
            UDim.new(
                0,
                8
            )

        AvatarCorner.Parent =
            AvatarCard

        local AvatarStroke =
            Instance.new(
                "UIStroke"
            )

        AvatarStroke.Name =
            "CART3R_AvatarGlow"

        AvatarStroke.Color =
            CTX.C.AccentBright

        AvatarStroke.Thickness =
            1.4

        AvatarStroke.Transparency =
            0.15

        AvatarStroke.Parent =
            AvatarCard

        local AvatarTitle =
            Instance.new(
                "TextLabel"
            )

        AvatarTitle.BackgroundTransparency =
            1

        AvatarTitle.Position =
            UDim2.fromOffset(
                10,
                7
            )

        AvatarTitle.Size =
            UDim2.new(
                1,
                -20,
                0,
                22
            )

        AvatarTitle.Font =
            Enum.Font.GothamSemibold

        AvatarTitle.TextSize =
            13

        AvatarTitle.TextXAlignment =
            Enum.TextXAlignment.Left

        AvatarTitle.TextColor3 =
            CTX.C.Font

        AvatarTitle.Text =
            "选中玩家 3D 预览 · 拖动旋转"

        AvatarTitle.Parent =
            AvatarCard

        local AvatarViewport =
            Instance.new(
                "ViewportFrame"
            )

        AvatarViewport.Name =
            "CART3R_SelectedPlayerViewport"

        AvatarViewport.Position =
            UDim2.fromOffset(
                8,
                34
            )

        AvatarViewport.Size =
            UDim2.new(
                1,
                -16,
                1,
                -42
            )

        AvatarViewport.BackgroundColor3 =
    Color3.fromRGB(
        20,
        6,
        10
    )

AvatarViewport.BackgroundTransparency =
    0.08

AvatarViewport.BorderSizePixel =
    0

AvatarViewport.Ambient =
    Color3.fromRGB(
        235,
        205,
        215
    )

AvatarViewport.LightColor =
    Color3.fromRGB(
        255,
        255,
        255
    )

AvatarViewport.LightDirection =
    Vector3.new(
        -0.8,
        -1,
        -0.6
    )

        AvatarViewport.Parent =
            AvatarCard

        local ViewCorner =
            Instance.new(
                "UICorner"
            )

        ViewCorner.CornerRadius =
            UDim.new(
                0,
                7
            )

        ViewCorner.Parent =
            AvatarViewport

        local WorldModel =
            Instance.new(
                "WorldModel"
            )

        WorldModel.Name =
            "AvatarWorld"

        WorldModel.Parent =
            AvatarViewport

        local ViewCamera =
            Instance.new(
                "Camera"
            )

        ViewCamera.Name =
            "AvatarCamera"

        ViewCamera.FieldOfView =
            28

        ViewCamera.Parent =
            AvatarViewport

        AvatarViewport.CurrentCamera =
            ViewCamera

        CTX.SelectedPlayerPreview =
            {
                Card = AvatarCard,
                Viewport = AvatarViewport,
                World = WorldModel,
                Camera = ViewCamera,
                Model = nil,
                Yaw = 0,
                LastName = nil,
            }

        local function ClearPreviewModel()

            local State =
                CTX.SelectedPlayerPreview

            if State.Model then

                pcall(
                    function()

                        State.Model:
                            Destroy()

                    end
                )

                State.Model =
                    nil
            end

            for _,
                Child
            in ipairs(
                State.World:
                    GetChildren()
            ) do

                pcall(
                    function()

                        Child:
                            Destroy()

                    end
                )
            end
        end

        CTX.RefreshSelectedPlayerPreview =
            function()

                local State =
                    CTX.SelectedPlayerPreview

                if
                    not State
                    or
                    not State.World
                then

                    return
                end

                local SelectedName =
                    CTX.Library.Options.PlayerTarget
                    and
                    CTX.Library.Options.PlayerTarget.Value
                    or
                    "所有人"

                if
                    SelectedName
                    ==
                    State.LastName
                    and
                    State.Model
                    and
                    State.Model.Parent
                then

                    return
                end

                State.LastName =
                    SelectedName

                ClearPreviewModel()

                if
                    not SelectedName
                    or
                    SelectedName == "所有人"
                then

                    AvatarTitle.Text =
                        "选中玩家 3D 预览 · 请先选择玩家"

                    return
                end

                local Target =
                    Players:
                        FindFirstChild(
                            tostring(
                                SelectedName
                            )
                        )

                if not Target then

                    AvatarTitle.Text =
                        "选中玩家 3D 预览 · 玩家已离开"

                    return
                end

                local Character =
                    Target.Character

                if not Character then

                    AvatarTitle.Text =
                        "选中玩家 3D 预览 · 等待角色"

                    return
                end

                local OldArchivable =
                    Character.Archivable

                Character.Archivable =
                    true

                local Success,
                    Clone =
                    pcall(
                        function()

                            return Character:
                                Clone()

                        end
                    )

                Character.Archivable =
                    OldArchivable

                if
                    not Success
                    or
                    not Clone
                then

                    AvatarTitle.Text =
                        "选中玩家 3D 预览 · 无法复制角色"

                    return
                end

                for _,
                    Object
                in ipairs(
                    Clone:
                        GetDescendants()
                ) do

                    if
                        Object:IsA(
                            "Script"
                        )
                        or
                        Object:IsA(
                            "LocalScript"
                        )
                    then

                        Object:
                            Destroy()

                    elseif
                        Object:IsA(
                            "BasePart"
                        )
                    then

                        Object.Anchored =
                            true

                        Object.CanCollide =
                            false

                        Object.CastShadow =
                            false

Object.LocalTransparencyModifier =
    0
                            
                    end
                end

                Clone.Name =
                    "Preview_"
                    ..
                    Target.Name

                Clone.Parent =
                    State.World

                State.Model =
                    Clone

                State.Yaw =
                    0

                pcall(
                    function()

                        Clone:
                            PivotTo(
                                CFrame.new(
                                    0,
                                    0,
                                    0
                                )
                            )

                        local BoxCF,
                            BoxSize =
                            Clone:
                                GetBoundingBox()

                        local Center =
                            BoxCF.Position

                        local Height =
    math.max(
        BoxSize.Y,
        4.5
    )

local Width =
    math.max(
        BoxSize.X,
        BoxSize.Z,
        2
    )

local Distance =
    math.max(
        Height * 1.42,
        Width * 2.35,
        6.8
    )

State.Camera.FieldOfView =
    30

State.Camera.CFrame =
    CFrame.lookAt(
        Center
        +
        Vector3.new(
            0,
            Height * 0.025,
            Distance
        ),

        Center
        +
        Vector3.new(
            0,
            Height * 0.025,
            0
        )
    )

                    end
                )

                AvatarTitle.Text =
                    "选中玩家："
                    ..
                    Target.DisplayName
                    ..
                    " (@"
                    ..
                    Target.Name
                    ..
                    ") · 拖动旋转"
            end

        local Dragging =
            false

        local LastX =
            0

        AvatarViewport.InputBegan:
            Connect(
                function(Input)

                    if
                        Input.UserInputType
                        ==
                        Enum.UserInputType.MouseButton1
                        or
                        Input.UserInputType
                        ==
                        Enum.UserInputType.Touch
                    then

                        Dragging =
                            true

                        LastX =
                            Input.Position.X
                    end
                end
            )

        AvatarViewport.InputEnded:
            Connect(
                function(Input)

                    if
                        Input.UserInputType
                        ==
                        Enum.UserInputType.MouseButton1
                        or
                        Input.UserInputType
                        ==
                        Enum.UserInputType.Touch
                    then

                        Dragging =
                            false
                    end
                end
            )

        CTX.PlayerAvatarInputChangedConnection =
    CTX.UserInputService.InputChanged:
        Connect(
                function(Input)

                    if not Dragging then
                        return
                    end

                    if
                        Input.UserInputType
                        ~=
                        Enum.UserInputType.MouseMovement
                        and
                        Input.UserInputType
                        ~=
                        Enum.UserInputType.Touch
                    then

                        return
                    end

                    local DeltaX =
                        Input.Position.X
                        -
                        LastX

                    LastX =
                        Input.Position.X

                    local State =
                        CTX.SelectedPlayerPreview

                    if
                        State
                        and
                        State.Model
                        and
                        State.Model.Parent
                    then

                        State.Yaw +=
                            DeltaX * 0.012

                        pcall(
                            function()

                                State.Model:
                                    PivotTo(
                                        CFrame.new(
                                            0,
                                            0,
                                            0
                                        )
                                        *
                                        CFrame.Angles(
                                            0,
                                            State.Yaw,
                                            0
                                        )
                                    )

                            end
                        )
                    end
                end
            )

        PlayerLeft:AddUIPassthrough(
            "SelectedPlayer3D",
            {
                Instance =
                    AvatarCard,

                Height =
                    260,
            }
        )

        task.spawn(
            function()

                while
                    not CTX.Unloaded
                do

                    pcall(
                        CTX.RefreshSelectedPlayerPreview
                    )

                    task.wait(
                        0.25
                    )
                end
            end
        )

        PlayerLeft:AddToggle(
            "PlayerHighlight",
            {
                Text = "高亮目标",
                Default = false,
            }
        )

        PlayerLeft:AddToggle(
            "PlayerInfo",
            {
                Text = "显示玩家信息",
                Default = false,
            }
        )

        --------------------------------------------------------
        -- MOVEMENT
        --------------------------------------------------------

        PlayerRight:AddToggle(
            "WalkSpeedEnabled",
            {
                Text = "启用移动速度",
                Default = false,
            }
        )

        PlayerRight:AddSlider(
            "WalkSpeedValue",
            {
                Text = "移动速度",
                Default = 24,
                Min = 8,
                Max = 150,
                Rounding = 0,
            }
        )

        PlayerRight:AddToggle(
            "JumpPowerEnabled",
            {
                Text = "启用跳跃调整",
                Default = false,
            }
        )

        PlayerRight:AddSlider(
            "JumpPowerValue",
            {
                Text = "跳跃力度",
                Default = 60,
                Min = 20,
                Max = 200,
                Rounding = 0,
            }
        )

        PlayerRight:AddToggle(
            "InfiniteJump",
            {
                Text = "无限跳跃",
                Default = false,
            }
        )

        PlayerRight:AddToggle(
            "NoClip",
            {
                Text = "穿墙",
                Default = false,
            }
        )



        --------------------------------------------------------
        -- PLAYER TARGET REFRESH
        --------------------------------------------------------

        CTX.RefreshPlayerTargetList =
            function()

                local Option =
                    CTX.Library.Options.PlayerTarget

                if not Option then
                    return
                end

                local Current =
                    Option.Value

                local Values = {
                    "所有人",
                }

                for _,
                    Player
                in ipairs(
                    Players:GetPlayers()
                ) do

                    if Player ~= LocalPlayer then

                        table.insert(
                            Values,
                            Player.Name
                        )
                    end
                end

                table.sort(
                    Values,

                    function(
                        A,
                        B
                    )

                        if A == "所有人" then
                            return true
                        end

                        if B == "所有人" then
                            return false
                        end

                        return
                            string.lower(A)
                            <
                            string.lower(B)
                    end
                )

                Option:SetValues(
                    Values
                )

                if
                    Current
                    and
                    table.find(
                        Values,
                        Current
                    )
                then

                    pcall(
                        function()

                            Option:SetValue(
                                Current
                            )
                        end
                    )

                else

                    pcall(
                        function()

                            Option:SetValue(
                                "所有人"
                            )
                        end
                    )
                end
            end

        CTX.RefreshPlayerTargetList()
    end
)

--============================================================
-- AIM UI
--============================================================

CART3R_Module(
    "AIM UI",

    function()

        local Tabs =
            CTX.Tabs

        local C =
            CTX.C

        local Library =
            CTX.Library

        CTX.AimLeft =
            Tabs.Aim:
                AddGroupbox({
                    Side = "Left",
                    Name = "自瞄控制",
                    Description = "AIMBOT",
                    IconName = "crosshair",
                })

        CTX.AimRight =
            Tabs.Aim:
                AddGroupbox({
                    Side = "Right",
                    Name = "样式预览",
                    Description = "PREVIEW",
                    IconName = "scan-eye",
                })

        local AimLeft =
            CTX.AimLeft

        local AimRight =
            CTX.AimRight

        AimLeft:AddToggle(
            "AimEnabled",
            {
                Text = "自瞄总开关",
                Default = false,
            }
        )

        AimLeft:AddDropdown(
            "AimActivation",
            {

                Values =
                    CTX.IsMobile
                    and
                    {
                        "始终",
                    }
                    or
                    {
                        "始终",
                        "按住右键",
                        "按住左键",
                    },

                Default = 1,
                Multi = false,
                Text = "触发方式",
            }
        )

        AimLeft:AddDropdown(
            "AimHitbox",
            {

                Values = {
                    "头部",
                    "胸部",
                    "根部",
                    "最近",
                },

                Default = 1,
                Multi = false,
                Text = "瞄准部位",
            }
        )

        AimLeft:AddDropdown(
            "AimPriority",
            {

                Values = {
                    "准星",
                    "距离",
                    "生命",
                },

                Default = 1,
                Multi = false,
                Text = "选择优先级",
            }
        )

        AimLeft:AddSlider(
            "AimFOV",
            {
                Text = "范围半径",
                Default = 180,
                Min = 30,
                Max = 600,
                Rounding = 0,
                Suffix = " px",
            }
        )

        AimLeft:AddSlider(
            "AimSmooth",
            {
                Text = "跟随速度",
                Default = 18,
                Min = 1,
                Max = 60,
                Rounding = 0,
            }
        )

        AimLeft:AddSlider(
            "AimMaxDistance",
            {
                Text = "最大目标距离",
                Default = 1500,
                Min = 50,
                Max = 5000,
                Rounding = 0,
                Suffix = " studs",
            }
        )

        AimLeft:AddToggle(
            "AimTeamCheck",
            {
                Text = "排除同队玩家",
                Default = true,
            }
        )

        AimLeft:AddToggle(
            "AimVisibility",
            {
                Text = "检查场景遮挡",
                Default = true,
            }
        )

        AimLeft:AddToggle(
            "AimSticky",
            {
                Text = "保持目标",
                Default = true,
            }
        )

        AimLeft:AddToggle(
            "AimPrediction",
            {
                Text = "移动预测",
                Default = false,
            }
        )

        AimLeft:AddSlider(
            "AimPredictionTime",
            {
                Text = "预测提前量",
                Default = 10,
                Min = 0,
                Max = 40,
                Rounding = 0,
                Suffix = " /100s",
            }
        )

        AimLeft:AddToggle(
            "AimInstant",
            {
                Text = "直接对准",
                Default = false,
            }
        )

        AimLeft:AddDivider(
            "显示"
        )

        --------------------------------------------------------
        -- 这里虽然默认 true，
        -- V8 Runtime 会强制要求 AimEnabled=true 后才显示。
        --------------------------------------------------------

        AimLeft:AddToggle(
            "AimShowFOV",
            {
                Text = "显示范围圈",
                Default = true,
            }
        )

        AimLeft:AddToggle(
            "AimShowDot",
            {
                Text = "显示目标圆点",
                Default = true,
            }
        )

        AimLeft:AddToggle(
            "AimShowLine",
            {
                Text = "显示目标连线",
                Default = false,
            }
        )

        AimLeft:
            AddLabel(
                "范围圈颜色"
            ):
            AddColorPicker(
                "AimFOVColor",
                {

                    Default =
                        C.AccentBright,

                    Title =
                        "范围圈颜色",

                    Transparency =
                        0,
                }
            )

        AimLeft:
            AddLabel(
                "锁定颜色"
            ):
            AddColorPicker(
                "AimTargetColor",
                {

                    Default =
                        Color3.fromRGB(
                            255,
                            80,
                            95
                        ),

                    Title =
                        "锁定目标颜色",

                    Transparency =
                        0,
                }
            )

        CTX.AimStatusLabel =
            AimLeft:
                AddLabel({
                    Text = "状态：未启用",
                    DoesWrap = true,
                })

        --------------------------------------------------------
        -- PREVIEW
        --------------------------------------------------------

        local PreviewRoot =
            Instance.new(
                "Frame"
            )

        PreviewRoot.Name =
            "CART3R_AimPreview"

        PreviewRoot.Size =
            UDim2.new(
                1,
                0,
                0,
                250
            )

        PreviewRoot.BackgroundColor3 =
            Color3.fromRGB(
                5,
                5,
                6
            )

        PreviewRoot.BorderSizePixel =
            0

        CTX.PreviewRoot =
            PreviewRoot

        local PreviewCorner =
            Instance.new(
                "UICorner"
            )

        PreviewCorner.CornerRadius =
            UDim.new(
                0,
                7
            )

        PreviewCorner.Parent =
            PreviewRoot

        local PreviewStroke =
            Instance.new(
                "UIStroke"
            )

        PreviewStroke.Color =
            C.Outline

        PreviewStroke.Thickness =
            1

        PreviewStroke.Transparency =
            0.15

        PreviewStroke.Parent =
            PreviewRoot

        local PreviewTitle =
            Instance.new(
                "TextLabel"
            )

        PreviewTitle.BackgroundTransparency =
            1

        PreviewTitle.Position =
            UDim2.fromOffset(
                12,
                8
            )

        PreviewTitle.Size =
            UDim2.new(
                1,
                -24,
                0,
                22
            )

        PreviewTitle.Font =
            Enum.Font.GothamSemibold

        PreviewTitle.TextSize =
            13

        PreviewTitle.TextXAlignment =
            Enum.TextXAlignment.Left

        PreviewTitle.TextColor3 =
            C.Font

        PreviewTitle.Text =
            "样式预览"

        PreviewTitle.Parent =
            PreviewRoot

        CTX.PreviewState =
            Instance.new(
                "TextLabel"
            )

        CTX.PreviewState.BackgroundTransparency =
            1

        CTX.PreviewState.AnchorPoint =
            Vector2.new(
                1,
                0
            )

        CTX.PreviewState.Position =
            UDim2.new(
                1,
                -12,
                0,
                8
            )

        CTX.PreviewState.Size =
            UDim2.fromOffset(
                80,
                22
            )

        CTX.PreviewState.Font =
            Enum.Font.GothamSemibold

        CTX.PreviewState.TextSize =
            12

        CTX.PreviewState.TextXAlignment =
            Enum.TextXAlignment.Right

        CTX.PreviewState.TextColor3 =
            C.AccentBright

        CTX.PreviewState.Text =
            "○ 未启用"

        CTX.PreviewState.Parent =
            PreviewRoot

        local DummyArea =
            Instance.new(
                "Frame"
            )

        DummyArea.BackgroundTransparency =
            1

        DummyArea.AnchorPoint =
            Vector2.new(
                0.5,
                0
            )

        DummyArea.Position =
            UDim2.new(
                0.5,
                0,
                0,
                42
            )

        DummyArea.Size =
            UDim2.fromOffset(
                150,
                165
            )

        DummyArea.Parent =
            PreviewRoot

        CTX.DummyArea =
            DummyArea

        local Box =
            Instance.new(
                "Frame"
            )

        Box.BackgroundTransparency =
            1

        Box.AnchorPoint =
            Vector2.new(
                0.5,
                0
            )

        Box.Position =
            UDim2.new(
                0.5,
                0,
                0,
                10
            )

        Box.Size =
            UDim2.fromOffset(
                92,
                132
            )

        Box.Parent =
            DummyArea

        local BoxStroke =
            Instance.new(
                "UIStroke"
            )

        BoxStroke.Color =
            Color3.fromRGB(
                255,
                65,
                75
            )

        BoxStroke.Thickness =
            2

        BoxStroke.Parent =
            Box

        local BoxCorner =
            Instance.new(
                "UICorner"
            )

        BoxCorner.CornerRadius =
            UDim.new(
                0,
                4
            )

        BoxCorner.Parent =
            Box

        --------------------------------------------------------
-- FIXED CART3R AIM DUMMY
-- 修复自瞄小人错位 / 层级 / 最近模式
--------------------------------------------------------

CTX.DummyNormalColor =
    Color3.fromRGB(
        78,
        18,
        24
    )

CTX.DummyHoverColor =
    Color3.fromRGB(
        135,
        27,
        37
    )

CTX.DummySelectedColor =
    Color3.fromRGB(
        225,
        42,
        56
    )

CTX.DummyStrokeColor =
    Color3.fromRGB(
        255,
        70,
        82
    )


CTX.DummyParts =
    {}

CTX.DummyPartTargets =
    {}


--------------------------------------------------------
-- 小人专用容器
-- 所有身体部位都相对于这个 Frame
-- 不再直接拿 DummyArea 定死位置
--------------------------------------------------------

local DummyCharacter =
    Instance.new(
        "Frame"
    )

DummyCharacter.Name =
    "CART3R_AimDummyCharacter"

DummyCharacter.AnchorPoint =
    Vector2.new(
        0.5,
        0
    )

DummyCharacter.Position =
    UDim2.new(
        0.5,
        0,
        0,
        18
    )

DummyCharacter.Size =
    UDim2.fromOffset(
        92,
        125
    )

DummyCharacter.BackgroundTransparency =
    1

DummyCharacter.BorderSizePixel =
    0

DummyCharacter.ZIndex =
    3

DummyCharacter.Parent =
    DummyArea

CTX.DummyCharacter =
    DummyCharacter


--------------------------------------------------------
-- 创建身体部位
--------------------------------------------------------

local function MakeDummyPart(
    Name,
    Position,
    Size,
    Radius,
    AimTarget,
    Rotation
)

    local Part =
        Instance.new(
            "TextButton"
        )

    Part.Name =
        Name

    Part.AnchorPoint =
        Vector2.new(
            0.5,
            0.5
        )

    Part.Position =
        Position

    Part.Size =
        Size

    Part.Rotation =
        Rotation
        or
        0

    Part.BackgroundColor3 =
        CTX.DummyNormalColor

    Part.BorderSizePixel =
        0

    Part.AutoButtonColor =
        false

    Part.Text =
        ""

    Part.ZIndex =
        5

    Part.Parent =
        DummyCharacter


    --------------------------------------------------------
    -- 圆角
    --------------------------------------------------------

    local Corner =
        Instance.new(
            "UICorner"
        )

    Corner.CornerRadius =
        UDim.new(
            0,
            Radius
            or
            4
        )

    Corner.Parent =
        Part


    --------------------------------------------------------
    -- 描边
    --------------------------------------------------------

    local Stroke =
        Instance.new(
            "UIStroke"
        )

    Stroke.Name =
        "SelectionStroke"

    Stroke.Color =
        CTX.DummyStrokeColor

    Stroke.Thickness =
        1.2

    Stroke.Transparency =
        0.12

    Stroke.Parent =
        Part


    CTX.DummyParts[
        Name
    ] =
        Part


    CTX.DummyPartTargets[
        Name
    ] =
        AimTarget


    --------------------------------------------------------
    -- 鼠标经过
    --------------------------------------------------------

    Part.MouseEnter:
        Connect(
            function()

                local Current =
                    Library.Options.AimHitbox
                    and
                    Library.Options.AimHitbox.Value

                if
                    Current
                    ~=
                    AimTarget
                then

                    Part.BackgroundColor3 =
                        CTX.DummyHoverColor
                end
            end
        )


    Part.MouseLeave:
        Connect(
            function()

                local Current =
                    Library.Options.AimHitbox
                    and
                    Library.Options.AimHitbox.Value

                if
                    Current
                    ~=
                    AimTarget
                then

                    Part.BackgroundColor3 =
                        CTX.DummyNormalColor
                end
            end
        )


    --------------------------------------------------------
    -- 手机点击 / 电脑点击
    --------------------------------------------------------

    --------------------------------------------------------
-- 点击身体部位
--------------------------------------------------------

Part.Activated:
    Connect(
        function()

            ------------------------------------------------
            -- 记录用户真正点的是哪一个小人部位
            ------------------------------------------------

            CTX.DummyVisualPart =
                Name


            ------------------------------------------------
            -- 自瞄实际逻辑仍然使用原来的
            -- 头部 / 胸部 / 根部
            ------------------------------------------------

            local Option =
                Library.Options.AimHitbox


            if
                Option
                and
                Option.SetValue
            then

                Option:
                    SetValue(
                        AimTarget
                    )
            end


            ------------------------------------------------
            -- 立即刷新，不等下拉框回调
            ------------------------------------------------

            if CTX.UpdateDummyAimSelection then

                CTX.UpdateDummyAimSelection(
                    Name
                )
            end

        end
    )


    return Part
end


--------------------------------------------------------
-- 头
--------------------------------------------------------

MakeDummyPart(

    "Head",

    UDim2.fromScale(
        0.5,
        0.13
    ),

    UDim2.fromOffset(
        27,
        27
    ),

    9,

    "头部"
)


--------------------------------------------------------
-- 胸口
--------------------------------------------------------

MakeDummyPart(

    "Torso",

    UDim2.fromScale(
        0.5,
        0.43
    ),

    UDim2.fromOffset(
        38,
        43
    ),

    6,

    "胸部"
)


--------------------------------------------------------
-- 左手
--------------------------------------------------------

MakeDummyPart(

    "LeftArm",

    UDim2.fromScale(
        0.25,
        0.43
    ),

    UDim2.fromOffset(
        13,
        45
    ),

    5,

    "胸部",

    5
)


--------------------------------------------------------
-- 右手
--------------------------------------------------------

MakeDummyPart(

    "RightArm",

    UDim2.fromScale(
        0.75,
        0.43
    ),

    UDim2.fromOffset(
        13,
        45
    ),

    5,

    "胸部",

    -5
)


--------------------------------------------------------
-- 腰 / 根部
--------------------------------------------------------

MakeDummyPart(

    "Root",

    UDim2.fromScale(
        0.5,
        0.64
    ),

    UDim2.fromOffset(
        30,
        15
    ),

    5,

    "根部"
)


--------------------------------------------------------
-- 左腿
--------------------------------------------------------

MakeDummyPart(

    "LeftLeg",

    UDim2.fromScale(
        0.39,
        0.83
    ),

    UDim2.fromOffset(
        16,
        43
    ),

    5,

    "根部",

    2
)


--------------------------------------------------------
-- 右腿
--------------------------------------------------------

MakeDummyPart(

    "RightLeg",

    UDim2.fromScale(
        0.61,
        0.83
    ),

    UDim2.fromOffset(
        16,
        43
    ),

    5,

    "根部",

    -2
)


--------------------------------------------------------
-- 头部锁定标记
--------------------------------------------------------

CTX.HeadDot =
    Instance.new(
        "Frame"
    )

CTX.HeadDot.Name =
    "AimHeadIndicator"

CTX.HeadDot.AnchorPoint =
    Vector2.new(
        0.5,
        0.5
    )

CTX.HeadDot.Position =
    UDim2.fromScale(
        0.5,
        0.13
    )

CTX.HeadDot.Size =
    UDim2.fromOffset(
        7,
        7
    )

CTX.HeadDot.BackgroundColor3 =
    Color3.fromRGB(
        255,
        110,
        120
    )

CTX.HeadDot.BorderSizePixel =
    0

CTX.HeadDot.ZIndex =
    8

CTX.HeadDot.Parent =
    DummyCharacter


local HeadDotCorner =
    Instance.new(
        "UICorner"
    )

HeadDotCorner.CornerRadius =
    UDim.new(
        1,
        0
    )

HeadDotCorner.Parent =
    CTX.HeadDot


--------------------------------------------------------
-- 中间准星效果
--------------------------------------------------------

local HeadDotStroke =
    Instance.new(
        "UIStroke"
    )

HeadDotStroke.Color =
    Color3.fromRGB(
        255,
        150,
        155
    )

HeadDotStroke.Thickness =
    1.3

HeadDotStroke.Transparency =
    0.05

HeadDotStroke.Parent =
    CTX.HeadDot


--------------------------------------------------------
-- 当前瞄准文字
--------------------------------------------------------

CTX.CurrentAimLabel =
    Instance.new(
        "TextLabel"
    )

CTX.CurrentAimLabel.Name =
    "CurrentAimLabel"

CTX.CurrentAimLabel.BackgroundTransparency =
    1

CTX.CurrentAimLabel.AnchorPoint =
    Vector2.new(
        0.5,
        0
    )

CTX.CurrentAimLabel.Position =
    UDim2.new(
        0.5,
        0,
        1,
        5
    )

CTX.CurrentAimLabel.Size =
    UDim2.new(
        1,
        40,
        0,
        18
    )

CTX.CurrentAimLabel.Font =
    Enum.Font.GothamSemibold

CTX.CurrentAimLabel.TextSize =
    11

CTX.CurrentAimLabel.TextColor3 =
    Color3.fromRGB(
        255,
        85,
        98
    )

CTX.CurrentAimLabel.Text =
    "当前瞄准：头部"

CTX.CurrentAimLabel.TextXAlignment =
    Enum.TextXAlignment.Center

CTX.CurrentAimLabel.ZIndex =
    9

CTX.CurrentAimLabel.Parent =
    DummyCharacter


--------------------------------------------------------
-- 刷新选择状态
--------------------------------------------------------

--------------------------------------------------------
-- 刷新小人选择
-- 点击哪里 → 哪里高亮 → 红点移动到哪里
--------------------------------------------------------

CTX.UpdateDummyAimSelection =
    function(
        ClickedPart
    )

        --------------------------------------------------------
        -- 当前真正的自瞄部位
        --------------------------------------------------------

        local Selected =
            Library.Options.AimHitbox
            and
            Library.Options.AimHitbox.Value
            or
            "头部"


        --------------------------------------------------------
        -- 情况 1：
        -- 用户直接点击右边小人的身体
        --------------------------------------------------------

        if ClickedPart then

            CTX.DummyVisualPart =
                ClickedPart


        --------------------------------------------------------
        -- 情况 2：
        -- 用户不是点小人
        -- 而是修改左边的“瞄准部位”下拉框
        --------------------------------------------------------

        else

            ----------------------------------------------------
            -- 头部
            ----------------------------------------------------

            if
                Selected
                ==
                "头部"
            then

                CTX.DummyVisualPart =
                    "Head"


            ----------------------------------------------------
            -- 胸部
            ----------------------------------------------------

            elseif
                Selected
                ==
                "胸部"
            then

                CTX.DummyVisualPart =
                    "Torso"


            ----------------------------------------------------
            -- 根部 / 腰
            ----------------------------------------------------

            elseif
                Selected
                ==
                "根部"
            then

                CTX.DummyVisualPart =
                    "Root"


            ----------------------------------------------------
            -- 最近：
            -- 没有固定身体位置
            ----------------------------------------------------

            elseif
                Selected
                ==
                "最近"
            then

                CTX.DummyVisualPart =
                    nil
            end
        end


        --------------------------------------------------------
        -- 记录当前视觉上真正选中的部位
        --------------------------------------------------------

        local VisualPart =
            CTX.DummyVisualPart


        --------------------------------------------------------
        -- 遍历小人的所有身体部位
        --------------------------------------------------------

        for Name,
            Part
        in pairs(
            CTX.DummyParts
        ) do

            local Stroke =
                Part:
                    FindFirstChild(
                        "SelectionStroke"
                    )


            ----------------------------------------------------
            -- 当前真正点中的身体部位
            -- 只有这一块变亮
            ----------------------------------------------------

            if
                VisualPart
                and
                Name
                ==
                VisualPart
            then

                Part.BackgroundColor3 =
                    CTX.DummySelectedColor


                if Stroke then

                    Stroke.Color =
                        Color3.fromRGB(
                            255,
                            135,
                            145
                        )

                    Stroke.Thickness =
                        2

                    Stroke.Transparency =
                        0
                end


            ----------------------------------------------------
            -- 最近模式
            ----------------------------------------------------

            elseif
                Selected
                ==
                "最近"
            then

                Part.BackgroundColor3 =
                    Color3.fromRGB(
                        100,
                        22,
                        29
                    )


                if Stroke then

                    Stroke.Color =
                        CTX.DummyStrokeColor

                    Stroke.Thickness =
                        1

                    Stroke.Transparency =
                        0.35
                end


            ----------------------------------------------------
            -- 没有选中的其他身体部位
            ----------------------------------------------------

            else

                Part.BackgroundColor3 =
                    CTX.DummyNormalColor


                if Stroke then

                    Stroke.Color =
                        CTX.DummyStrokeColor

                    Stroke.Thickness =
                        1.2

                    Stroke.Transparency =
                        0.12
                end
            end
        end


        --------------------------------------------------------
        -- 红点移动
        --------------------------------------------------------

        if CTX.HeadDot then

            ----------------------------------------------------
            -- 有具体选择的身体部位
            ----------------------------------------------------

            if
                VisualPart
                and
                CTX.DummyParts[
                    VisualPart
                ]
            then

                local SelectedPart =
                    CTX.DummyParts[
                        VisualPart
                    ]


                ------------------------------------------------
                -- 红点的位置直接使用被点击部位的位置
                ------------------------------------------------

                CTX.HeadDot.Position =
                    SelectedPart.Position


                ------------------------------------------------
                -- 显示红点
                ------------------------------------------------

                CTX.HeadDot.Visible =
                    true


                ------------------------------------------------
                -- 确保红点显示在身体最上面
                ------------------------------------------------

                CTX.HeadDot.ZIndex =
                    SelectedPart.ZIndex
                    +
                    10


            ----------------------------------------------------
            -- 最近模式不固定红点
            ----------------------------------------------------

            else

                CTX.HeadDot.Visible =
                    false
            end
        end


        --------------------------------------------------------
        -- 修改小人下面的文字
        --------------------------------------------------------

        if CTX.CurrentAimLabel then

            local DisplayName =
                Selected


            ----------------------------------------------------
            -- 头
            ----------------------------------------------------

            if
                VisualPart
                ==
                "Head"
            then

                DisplayName =
                    "头部"


            ----------------------------------------------------
            -- 胸
            ----------------------------------------------------

            elseif
                VisualPart
                ==
                "Torso"
            then

                DisplayName =
                    "胸部"


            ----------------------------------------------------
            -- 腰 / 根部
            ----------------------------------------------------

            elseif
                VisualPart
                ==
                "Root"
            then

                DisplayName =
                    "根部"


            ----------------------------------------------------
            -- 左手
            ----------------------------------------------------

            elseif
                VisualPart
                ==
                "LeftArm"
            then

                DisplayName =
                    "左手"


            ----------------------------------------------------
            -- 右手
            ----------------------------------------------------

            elseif
                VisualPart
                ==
                "RightArm"
            then

                DisplayName =
                    "右手"


            ----------------------------------------------------
            -- 左腿
            ----------------------------------------------------

            elseif
                VisualPart
                ==
                "LeftLeg"
            then

                DisplayName =
                    "左腿"


            ----------------------------------------------------
            -- 右腿
            ----------------------------------------------------

            elseif
                VisualPart
                ==
                "RightLeg"
            then

                DisplayName =
                    "右腿"
            end


            CTX.CurrentAimLabel.Text =
                "当前瞄准："
                ..
                tostring(
                    DisplayName
                )
        end
    end


--------------------------------------------------------
-- 下拉框改变时刷新
--------------------------------------------------------

if
    Library.Options.AimHitbox
then

    Library.Options.AimHitbox:
        OnChanged(
            function()

                CTX.UpdateDummyAimSelection()

            end
        )
end


CTX.UpdateDummyAimSelection()

        CTX.PreviewName =
            Instance.new(
                "TextLabel"
            )

        CTX.PreviewName.BackgroundTransparency =
            1

        CTX.PreviewName.Position =
            UDim2.fromOffset(
                0,
                0
            )

        CTX.PreviewName.Size =
            UDim2.new(
                1,
                0,
                0,
                18
            )

        CTX.PreviewName.Font =
            Enum.Font.GothamSemibold

        CTX.PreviewName.TextSize =
            12

        CTX.PreviewName.TextColor3 =
            C.Font

        CTX.PreviewName.Text =
            "暂无目标"

CTX.PreviewName.ZIndex =
    10

        CTX.PreviewName.Parent =
            DummyArea

        CTX.PreviewHealth =
            Instance.new(
                "TextLabel"
            )

        CTX.PreviewHealth.BackgroundTransparency =
            1

        CTX.PreviewHealth.Position =
            UDim2.fromOffset(
                3,
                72
            )

        CTX.PreviewHealth.Size =
            UDim2.fromOffset(
                28,
                20
            )

        CTX.PreviewHealth.Font =
            Enum.Font.GothamSemibold

        CTX.PreviewHealth.TextSize =
            13

        CTX.PreviewHealth.TextColor3 =
            C.AccentBright

        CTX.PreviewHealth.Text =
            "--"

        CTX.PreviewHealth.Parent =
            DummyArea

        local PreviewHealthBarBack =
            Instance.new(
                "Frame"
            )

        PreviewHealthBarBack.Position =
            UDim2.fromOffset(
                31,
                48
            )

        PreviewHealthBarBack.Size =
            UDim2.fromOffset(
                5,
                72
            )

        PreviewHealthBarBack.BackgroundColor3 =
            Color3.fromRGB(
                35,
                35,
                38
            )

        PreviewHealthBarBack.BorderSizePixel =
            0

        PreviewHealthBarBack.ClipsDescendants =
            true

        PreviewHealthBarBack.ZIndex =
            4

        PreviewHealthBarBack.Parent =
            DummyArea

        local HealthBarCorner =
            Instance.new(
                "UICorner"
            )

        HealthBarCorner.CornerRadius =
            UDim.new(
                1,
                0
            )

        HealthBarCorner.Parent =
            PreviewHealthBarBack

        CTX.PreviewHealthBarFill =
            Instance.new(
                "Frame"
            )

        CTX.PreviewHealthBarFill.AnchorPoint =
            Vector2.new(
                0,
                1
            )

        CTX.PreviewHealthBarFill.Position =
            UDim2.new(
                0,
                0,
                1,
                0
            )

        CTX.PreviewHealthBarFill.Size =
            UDim2.new(
                1,
                0,
                0,
                0
            )

        CTX.PreviewHealthBarFill.BackgroundColor3 =
            Color3.fromRGB(
                255,
                65,
                75
            )

        CTX.PreviewHealthBarFill.BorderSizePixel =
            0

        CTX.PreviewHealthBarFill.ZIndex =
            5

        CTX.PreviewHealthBarFill.Parent =
            PreviewHealthBarBack

        local HealthFillCorner =
            Instance.new(
                "UICorner"
            )

        HealthFillCorner.CornerRadius =
            UDim.new(
                1,
                0
            )

        HealthFillCorner.Parent =
            CTX.PreviewHealthBarFill

        CTX.PreviewDistance =
            Instance.new(
                "TextLabel"
            )

        CTX.PreviewDistance.BackgroundTransparency =
            1

        CTX.PreviewDistance.Position =
            UDim2.fromOffset(
                36,
                163
            )

        CTX.PreviewDistance.Size =
            UDim2.fromOffset(
                80,
                18
            )

        CTX.PreviewDistance.Font =
            Enum.Font.Gotham

        CTX.PreviewDistance.TextSize =
            12

        CTX.PreviewDistance.TextColor3 =
            C.Font

        CTX.PreviewDistance.Text =
            "-- studs"

        CTX.PreviewDistance.Parent =
            DummyArea

        CTX.PreviewTracer =
            Instance.new(
                "Frame"
            )

        CTX.PreviewTracer.AnchorPoint =
            Vector2.new(
                0.5,
                0
            )

        CTX.PreviewTracer.Position =
            UDim2.new(
                0.5,
                0,
                0,
                171
            )

        CTX.PreviewTracer.Size =
            UDim2.fromOffset(
                2,
                42
            )

        CTX.PreviewTracer.BackgroundColor3 =
            C.AccentBright

        CTX.PreviewTracer.BorderSizePixel =
            0

        CTX.PreviewTracer.Parent =
            PreviewRoot

        AimRight:
            AddUIPassthrough(
                "AimPreviewCard",
                {
                    Instance = PreviewRoot,
                    Height = 250,
                }
            )
    end
)

--============================================================
-- VISUAL + WORLD UI
--============================================================

CART3R_Module(
    "VISUAL WORLD UI",

    function()

        local Tabs =
            CTX.Tabs

        local C =
            CTX.C

        local VisualLeft =
            Tabs.Visual:
                AddGroupbox({
                    Side = "Left",
                    Name = "视觉",
                    Description = "VISUAL",
                    IconName = "eye",
                })

        local VisualRight =
            Tabs.Visual:
                AddGroupbox({
                    Side = "Right",
                    Name = "界面视觉",
                    Description = "INTERFACE",
                    IconName = "monitor",
                })

        CTX.VisualLeft =
            VisualLeft

        CTX.VisualRight =
            VisualRight

        VisualLeft:AddToggle(
            "VisualMaster",
            {
                Text = "ESP 总开关",
                Default = false,
            }
        )

        VisualLeft:AddDivider()

        VisualLeft:AddToggle(
            "VisualHighlight",
            {
                Text = "角色高亮",
                Default = true,
            }
        )

        VisualLeft:AddToggle(
            "VisualNames",
            {
                Text = "玩家名称",
                Default = true,
            }
        )

        VisualLeft:AddToggle(
            "VisualDistance",
            {
                Text = "玩家距离",
                Default = true,
            }
        )

        VisualLeft:AddToggle(
            "VisualHealth",
            {
                Text = "生命值",
                Default = true,
            }
        )

        VisualLeft:AddDivider()

VisualLeft:AddToggle(
            "VisualUseTeamColors",
            {
                Text = "使用游戏队伍颜色",
                Default = true,
            }
        )

        VisualLeft:AddToggle(
            "VisualTeamCheck",
            {
                Text = "忽略同队玩家",
                Default = false,
            }
        )

        VisualLeft:AddDropdown(
            "VisualTargetMode",
            {

                Values = {
                    "全部玩家",
                    "玩家页选中目标",
                },

                Default = 1,
                Multi = false,
                Text = "ESP目标",
            }
        )

        VisualLeft:AddSlider(
            "VisualDistanceLimit",
            {
                Text = "最大显示距离",
                Default = 1500,
                Min = 50,
                Max = 5000,
                Rounding = 0,
                Suffix = " studs",
            }
        )

        VisualLeft:AddDivider()

        VisualLeft:
            AddLabel(
                "轮廓颜色"
            ):
            AddColorPicker(
                "VisualAccentColor",
                {

                    Default =
                        C.AccentBright,

                    Title =
                        "ESP轮廓颜色",

                    Transparency =
                        0,
                }
            )

        VisualLeft:
            AddLabel(
                "填充颜色"
            ):
            AddColorPicker(
                "VisualFillColor",
                {

                    Default =
                        C.Accent,

                    Title =
                        "ESP填充颜色",

                    Transparency =
                        0,
                }
            )

        VisualLeft:AddSlider(
            "VisualFillTransparency",
            {
                Text = "填充透明度",
                Default = 82,
                Min = 0,
                Max = 100,
                Rounding = 0,
                Suffix = "%",
            }
        )

        VisualLeft:AddSlider(
            "VisualOutlineTransparency",
            {
                Text = "轮廓透明度",
                Default = 0,
                Min = 0,
                Max = 100,
                Rounding = 0,
                Suffix = "%",
            }
        )

        VisualRight:AddToggle(
            "UIAnimations",
            {

                Text =
                    "界面动画",

                Default =
                    true,

                Callback =
                    function(Value)

                        pcall(
                            function()

                                CTX.Window:
                                    SetAnimations(
                                        {
                                            ToggleWindow = Value,
                                            TabSwitch = Value,
                                            Groupbox = Value,
                                            Dropdown = Value,
                                            KeyPicker = Value,
                                        },
                                        0.18,
                                        14,
                                        "right"
                                    )
                            end
                        )
                    end,
            }
        )

        VisualRight:AddSlider(
            "SidebarWidth",
            {

                Text =
                    "图标栏宽度",

                Default =
                    54,

                Min =
                    48,

                Max =
                    72,

                Rounding =
                    0,

                Suffix =
                    "px",

                Callback =
                    function(Value)

                        pcall(
                            function()

                                CTX.Window:
                                    SetSidebarWidth(
                                        Value
                                    )
                            end
                        )
                    end,
            }
        )

        VisualRight:AddSlider(
            "WindowCorner",
            {

                Text =
                    "窗口圆角",

                Default =
                    9,

                Min =
                    0,

                Max =
                    18,

                Rounding =
                    0,

                Suffix =
                    "px",

                Callback =
                    function(Value)

                        pcall(
                            function()

                                CTX.Window:
                                    SetCornerRadius(
                                        Value
                                    )
                            end
                        )
                    end,
            }
        )

        --------------------------------------------------------
        -- WORLD
        --------------------------------------------------------

        local WorldLeft =
            Tabs.World:
                AddGroupbox({
                    Side = "Left",
                    Name = "环境",
                    Description = "WORLD",
                    IconName = "sun",
                })

        local WorldRight =
            Tabs.World:
                AddGroupbox({
                    Side = "Right",
                    Name = "环境参数",
                    Description = "ENVIRONMENT",
                    IconName = "cloud",
                })

        CTX.WorldLeft =
            WorldLeft

        CTX.WorldRight =
            WorldRight

        WorldLeft:AddToggle(
            "WorldEnabled",
            {
                Text = "环境模块",
                Default = false,
            }
        )

        WorldLeft:AddDivider()

        WorldLeft:AddToggle(
            "FullBright",
            {
                Text = "高亮环境",
                Default = false,
            }
        )

        WorldLeft:AddToggle(
            "RemoveFog",
            {
                Text = "关闭雾效",
                Default = false,
            }
        )

        WorldLeft:AddToggle(
            "RemoveBlur",
            {
                Text = "关闭模糊",
                Default = false,
            }
        )

        WorldLeft:AddToggle(
            "RemoveAtmosphere",
            {
                Text = "关闭大气效果",
                Default = false,
            }
        )

        WorldRight:AddSlider(
            "BrightnessValue",
            {
                Text = "亮度",
                Default = 2,
                Min = 0,
                Max = 10,
                Rounding = 1,
            }
        )

        WorldRight:AddSlider(
            "ClockTimeValue",
            {
                Text = "时间",
                Default = 14,
                Min = 0,
                Max = 24,
                Rounding = 1,
                Suffix = "h",
            }
        )

        WorldRight:AddDropdown(
            "WorldPreset",
            {

                Values = {
                    "默认",
                    "夜晚",
                    "深红",
                    "黑暗",
                    "明亮",
                },

                Default = 1,
                Multi = false,
                Text = "环境预设",
            }
        )

        WorldRight:AddDivider()

        WorldRight:AddDropdown(
            "WeatherMode",
            {
                Values = {
                    "关闭",
                    "下雨",
                    "下雪",
                    "雷暴",
                    "樱花",
                },

                Default = 1,
                Multi = false,
                Text = "天气",
            }
        )
    end
)

--============================================================

--============================================================
-- CART3R EMOTE CORE V1
-- 7yd7 OPEN SOURCE DATA / CART3R OBSIDIAN UI
--============================================================

CART3R_Module(
    "EMOTE CORE",

    function()

        local Library =
            CTX.Library

        local HttpService =
            CTX.HttpService

        local LocalPlayer =
            CTX.LocalPlayer

        --------------------------------------------------------
        -- URLS
        --------------------------------------------------------

        CTX.EMOTE_DATA_URL =
            "https://raw.githubusercontent.com/7yd7/sniper-Emote/refs/heads/test/EmoteSniper.json"

        CTX.ANIMATION_DATA_URL =
            "https://raw.githubusercontent.com/7yd7/sniper-Emote/refs/heads/test/AnimationSniper.json"

        CTX.ANIMATION_OFFSALE_URL =
            "https://raw.githubusercontent.com/7yd7/sniper-Emote/refs/heads/test/AnimationSniperoffsale.json"

        --------------------------------------------------------
        -- FILES
        --------------------------------------------------------

        CTX.EMOTE_FOLDER =
            "CART3R"

        CTX.EMOTE_FAVORITES_FILE =
            "CART3R/emote_favorites.json"

        CTX.ANIMATION_FAVORITES_FILE =
            "CART3R/animation_favorites.json"

        --------------------------------------------------------
        -- STATE
        --------------------------------------------------------

        CTX.EmoteState = {

            Emotes =
                {},

            Animations =
                {},

            FilteredEmotes =
                {},

            FilteredAnimations =
                {},

            FavoriteEmotes =
                {},

            FavoriteAnimations =
                {},

            CurrentTrack =
                nil,

            CurrentAnimationPack =
                nil,

            OriginalAnimate =
                {},

            Loading =
                false,
        }

        --------------------------------------------------------
        -- ENSURE FOLDER
        --------------------------------------------------------

        if
            type(isfolder) == "function"
            and
            type(makefolder) == "function"
        then

            if not isfolder(
                CTX.EMOTE_FOLDER
            ) then

                pcall(
                    makefolder,
                    CTX.EMOTE_FOLDER
                )
            end
        end

        --------------------------------------------------------
        -- JSON GET
        --------------------------------------------------------

        CTX.EmoteHttpJSON =
            function(URL)

                local Success,
                    Body =
                    pcall(
                        function()

                            return game:
                                HttpGet(
                                    URL,
                                    true
                                )
                        end
                    )

                if
                    not Success
                    or
                    type(Body) ~= "string"
                    or
                    Body == ""
                then

                    return nil
                end

                local DecodeSuccess,
                    Data =
                    pcall(
                        function()

                            return HttpService:
                                JSONDecode(
                                    Body
                                )
                        end
                    )

                if not DecodeSuccess then

                    return nil
                end

                return Data
            end

        --------------------------------------------------------
        -- SAVE JSON
        --------------------------------------------------------

        CTX.EmoteSaveJSON =
            function(
                File,
                Data
            )

                if
                    type(writefile)
                    ~=
                    "function"
                then

                    return false
                end

                local Success =
                    pcall(
                        function()

                            writefile(
                                File,
                                HttpService:
                                    JSONEncode(
                                        Data
                                    )
                            )
                        end
                    )

                return Success
            end

        --------------------------------------------------------
        -- LOAD JSON
        --------------------------------------------------------

        CTX.EmoteLoadJSON =
            function(
                File
            )

                if
                    type(isfile)
                    ~=
                    "function"
                    or
                    type(readfile)
                    ~=
                    "function"
                    or
                    not isfile(File)
                then

                    return {}
                end

                local Success,
                    Data =
                    pcall(
                        function()

                            return HttpService:
                                JSONDecode(
                                    readfile(
                                        File
                                    )
                                )
                        end
                    )

                if
                    Success
                    and
                    type(Data)
                    ==
                    "table"
                then

                    return Data
                end

                return {}
            end

        --------------------------------------------------------
        -- LOAD FAVORITES
        --------------------------------------------------------

        CTX.EmoteState.FavoriteEmotes =
            CTX.EmoteLoadJSON(
                CTX.EMOTE_FAVORITES_FILE
            )

        CTX.EmoteState.FavoriteAnimations =
            CTX.EmoteLoadJSON(
                CTX.ANIMATION_FAVORITES_FILE
            )

        --------------------------------------------------------
        -- FAVORITE CHECK
        --------------------------------------------------------

        CTX.IsFavoriteEmote =
            function(Id)

                Id =
                    tostring(
                        Id
                    )

                for _,
                    Data
                in ipairs(
                    CTX.EmoteState.FavoriteEmotes
                ) do

                    if
                        tostring(
                            Data.id
                        )
                        ==
                        Id
                    then

                        return true
                    end
                end

                return false
            end

        CTX.IsFavoriteAnimation =
            function(Id)

                Id =
                    tostring(
                        Id
                    )

                for _,
                    Data
                in ipairs(
                    CTX.EmoteState.FavoriteAnimations
                ) do

                    if
                        tostring(
                            Data.id
                        )
                        ==
                        Id
                    then

                        return true
                    end
                end

                return false
            end

        --------------------------------------------------------
        -- TOGGLE EMOTE FAVORITE
        --------------------------------------------------------

        CTX.ToggleEmoteFavorite =
            function(
                Data
            )

                if
                    type(Data)
                    ~=
                    "table"
                then

                    return
                end

                local Found =
                    nil

                for Index,
                    Favorite
                in ipairs(
                    CTX.EmoteState.FavoriteEmotes
                ) do

                    if
                        tostring(
                            Favorite.id
                        )
                        ==
                        tostring(
                            Data.id
                        )
                    then

                        Found =
                            Index

                        break
                    end
                end

                if Found then

                    table.remove(
                        CTX.EmoteState.FavoriteEmotes,
                        Found
                    )

                    CTX.Notify(
                        "动作收藏",
                        "已取消收藏："
                        ..
                        tostring(
                            Data.name
                        ),
                        "star-off",
                        2
                    )

                else

                    table.insert(
                        CTX.EmoteState.FavoriteEmotes,
                        {
                            id =
                                Data.id,

                            name =
                                Data.name,
                        }
                    )

                    CTX.Notify(
                        "动作收藏",
                        "已收藏："
                        ..
                        tostring(
                            Data.name
                        ),
                        "star",
                        2
                    )
                end

                CTX.EmoteSaveJSON(
                    CTX.EMOTE_FAVORITES_FILE,
                    CTX.EmoteState.FavoriteEmotes
                )

                if CTX.RefreshEmoteFavorites then

                    CTX.RefreshEmoteFavorites()
                end
            end

        --------------------------------------------------------
        -- TOGGLE ANIMATION FAVORITE
        --------------------------------------------------------

        CTX.ToggleAnimationFavorite =
            function(
                Data
            )

                if
                    type(Data)
                    ~=
                    "table"
                then

                    return
                end

                local Found =
                    nil

                for Index,
                    Favorite
                in ipairs(
                    CTX.EmoteState.FavoriteAnimations
                ) do

                    if
                        tostring(
                            Favorite.id
                        )
                        ==
                        tostring(
                            Data.id
                        )
                    then

                        Found =
                            Index

                        break
                    end
                end

                if Found then

                    table.remove(
                        CTX.EmoteState.FavoriteAnimations,
                        Found
                    )

                    CTX.Notify(
                        "动作包收藏",
                        "已取消收藏："
                        ..
                        tostring(
                            Data.name
                        ),
                        "star-off",
                        2
                    )

                else

                    table.insert(
                        CTX.EmoteState.FavoriteAnimations,
                        Data
                    )

                    CTX.Notify(
                        "动作包收藏",
                        "已收藏："
                        ..
                        tostring(
                            Data.name
                        ),
                        "star",
                        2
                    )
                end

                CTX.EmoteSaveJSON(
                    CTX.ANIMATION_FAVORITES_FILE,
                    CTX.EmoteState.FavoriteAnimations
                )

                if CTX.RefreshAnimationFavorites then

                    CTX.RefreshAnimationFavorites()
                end
            end

        --------------------------------------------------------
        -- CURRENT HUMANOID
        --------------------------------------------------------

        CTX.GetEmoteHumanoid =
            function()

                local Character =
                    LocalPlayer.Character

                if not Character then

                    return nil
                end

                return Character:
                    FindFirstChildOfClass(
                        "Humanoid"
                    )
            end

        --------------------------------------------------------
        -- STOP CURRENT EMOTE
        --------------------------------------------------------

        CTX.StopCurrentEmote =
            function()

                local Track =
                    CTX.EmoteState.CurrentTrack

                if Track then

                    pcall(
                        function()

                            Track:
                                Stop(
                                    0.15
                                )
                        end
                    )

                    CTX.EmoteState.CurrentTrack =
                        nil
                end
                local AnimationObject =
    CTX.EmoteState.CurrentAnimationObject

if AnimationObject then

    pcall(
        function()

            AnimationObject:Destroy()

        end
    )

    CTX.EmoteState.CurrentAnimationObject =
        nil
end
            end

        --------------------------------------------------------
        -- PLAY EMOTE
        --------------------------------------------------------

        --------------------------------------------------------
-- PLAY EMOTE V2
--------------------------------------------------------

--------------------------------------------------------
-- PLAY EMOTE V3 FIXED
--------------------------------------------------------

CTX.ResolveCART3REmoteAnimationId =
    function(Data)

        if type(Data) ~= "table" then
            return nil
        end

        local function NormalizeId(Value)

            if Value == nil then
                return nil
            end

            local Text =
                tostring(Value)

            local Numeric =
                tonumber(
                    Text:
                        match(
                            "%d+"
                        )
                )

            if
                Numeric
                and
                Numeric > 0
            then

                return Numeric
            end

            return nil
        end

        ------------------------------------------------
        -- 如果 JSON 本身有真实 AnimationId
        ------------------------------------------------

        local Direct =
            Data.animationId
            or
            Data.AnimationId
            or
            Data.assetId
            or
            Data.AssetId

        local DirectId =
            NormalizeId(
                Direct
            )

        if DirectId then

            return DirectId
        end

        ------------------------------------------------
        -- 原始 Emote ID
        ------------------------------------------------

        local OriginalId =
            NormalizeId(
                Data.animationId
                or
                Data.AnimationId
                or
                Data.assetId
                or
                Data.AssetId
                or
                Data.id
            )

        if not OriginalId then

            return nil
        end

        ------------------------------------------------
        -- 尝试从商城资产内部寻找 Animation
        ------------------------------------------------

------------------------------------------------
        -- 优先通过 GetObjects 获取动作内部 Animation
        ------------------------------------------------

        local ObjectSuccess,
            Objects =
            pcall(
                function()

                    return game:GetObjects(
                        "rbxassetid://"
                        ..
                        tostring(
                            OriginalId
                        )
                    )

                end
            )

        if
            ObjectSuccess
            and
            type(
                Objects
            ) == "table"
        then

            for _,
                RootObject
            in ipairs(
                Objects
            ) do

                local FoundAnimation =
                    nil

                if
                    RootObject:
                        IsA(
                            "Animation"
                        )
                then

                    FoundAnimation =
                        RootObject

                else

                    FoundAnimation =
                        RootObject:
                            FindFirstChildWhichIsA(
                                "Animation",
                                true
                            )
                end

                if
                    FoundAnimation
                    and
                    FoundAnimation.AnimationId
                then

                    local Parsed =
                        NormalizeId(
                            FoundAnimation.AnimationId
                        )

                    for _,
                        Object
                    in ipairs(
                        Objects
                    ) do

                        pcall(
                            function()

                                Object:
                                    Destroy()

                            end
                        )
                    end

                    if Parsed then
                        return Parsed
                    end
                end
            end

            for _,
                Object
            in ipairs(
                Objects
            ) do

                pcall(
                    function()

                        Object:
                            Destroy()

                    end
                )
            end
        end

        ------------------------------------------------
        -- InsertService 回退方案
        ------------------------------------------------

        local InsertService =
            game:GetService(
                "InsertService"
            )

        local Success,
            Asset =
            pcall(
                function()

                    return InsertService:
                        LoadAsset(
                            OriginalId
                        )

                end
            )

        if
            Success
            and
            Asset
        then

            local FoundAnimation =
                Asset:
                    FindFirstChildWhichIsA(
                        "Animation",
                        true
                    )

            if
                FoundAnimation
                and
                FoundAnimation.AnimationId
            then

                local Parsed =
                    NormalizeId(
                        FoundAnimation.AnimationId
                    )

                pcall(
                    function()

                        Asset:
                            Destroy()

                    end
                )

                if Parsed then

                    return Parsed
                end
            end

            pcall(
                function()

                    Asset:
                        Destroy()

                end
            )
        end

        ------------------------------------------------
        -- 最后才回退原 ID
        ------------------------------------------------

        return OriginalId
    end


CTX.PlayCART3REmote =
    function(
        Data
    )

        if
            type(Data) ~= "table"
            or
            not Data.id
        then

            CTX.Notify(
                "动作",
                "动作数据无效",
                "triangle-alert",
                3
            )

            return false
        end

        local Character =
            LocalPlayer.Character

        if not Character then

            CTX.Notify(
                "动作",
                "当前角色不存在",
                "triangle-alert",
                3
            )

            return false
        end

        local Humanoid =
            Character:
                FindFirstChildOfClass(
                    "Humanoid"
                )

        if not Humanoid then

            CTX.Notify(
                "动作",
                "没有找到 Humanoid",
                "triangle-alert",
                3
            )

            return false
        end

        ------------------------------------------------
        -- R6 / R15
        ------------------------------------------------

        if
            Humanoid.RigType
            ==
            Enum.HumanoidRigType.R6
        then

            CTX.Notify(
                "动作",
                "当前是 R6，部分商城动作仅支持 R15",
                "triangle-alert",
                4
            )
        end

        ------------------------------------------------
        -- GET ANIMATOR
        ------------------------------------------------

        local Animator =
            Humanoid:
                FindFirstChildOfClass(
                    "Animator"
                )

        if not Animator then

            local Success,
                Result =
                pcall(
                    function()

                        return Humanoid:
                            WaitForChild(
                                "Animator",
                                3
                            )

                    end
                )

            if Success then

                Animator =
                    Result
            end
        end

        if not Animator then

            CTX.Notify(
                "动作",
                "角色 Animator 不存在",
                "triangle-alert",
                4
            )

            return false
        end

        ------------------------------------------------
        -- RESOLVE REAL ANIMATION ID
        ------------------------------------------------

        local AnimationId =
            CTX.ResolveCART3REmoteAnimationId(
                Data
            )

        if not AnimationId then

            CTX.Notify(
                "动作",
                "无法取得真实 AnimationId",
                "triangle-alert",
                4
            )

            return false
        end

        ------------------------------------------------
        -- STOP OLD
        ------------------------------------------------

        CTX.StopCurrentEmote()

        ------------------------------------------------
        -- STOP OTHER ACTION TRACKS
        ------------------------------------------------

        pcall(
            function()

                for _,
                    ExistingTrack
                in ipairs(
                    Animator:
                        GetPlayingAnimationTracks()
                )
                do

                    if
                        ExistingTrack.Priority
                        ==
                        Enum.AnimationPriority.Action
                        or
                        ExistingTrack.Priority
                        ==
                        Enum.AnimationPriority.Action2
                        or
                        ExistingTrack.Priority
                        ==
                        Enum.AnimationPriority.Action3
                        or
                        ExistingTrack.Priority
                        ==
                        Enum.AnimationPriority.Action4
                    then

                        ExistingTrack:
                            Stop(
                                0.08
                            )
                    end
                end

            end
        )

        ------------------------------------------------
        -- CREATE ANIMATION
        ------------------------------------------------

        local Animation =
            Instance.new(
                "Animation"
            )

        Animation.Name =
            "CART3R_EMOTE"

        Animation.AnimationId =
            "rbxassetid://"
            ..
            tostring(
                AnimationId
            )

        ------------------------------------------------
        -- LOAD
        ------------------------------------------------

        local Success,
            TrackOrError =
            pcall(
                function()

                    return Animator:
                        LoadAnimation(
                            Animation
                        )

                end
            )

        if
            not Success
            or
            not TrackOrError
            or
            not TrackOrError:
                IsA(
                    "AnimationTrack"
                )
        then

            pcall(
                function()

                    Animation:
                        Destroy()

                end
            )

            CTX.Notify(
                "动作加载失败",
                tostring(
                    TrackOrError
                    or
                    "没有生成 AnimationTrack"
                ),
                "triangle-alert",
                5
            )

            return false
        end

        local Track =
            TrackOrError

        ------------------------------------------------
        -- CONFIG
        ------------------------------------------------

        Track.Priority =
            Enum.AnimationPriority.Action4

        Track.Looped =
            Library.Toggles.EmoteLoop
            and
            Library.Toggles.EmoteLoop.Value
            or
            false

        local Speed =
            tonumber(
                Library.Options.EmoteSpeed
                and
                Library.Options.EmoteSpeed.Value
            )
            or
            100

        ------------------------------------------------
        -- PLAY
        ------------------------------------------------

        local PlaySuccess,
            PlayError =
            pcall(
                function()

                    Track:
                        Play(
                            0.1,
                            1,
                            math.max(
                                0.05,
                                Speed / 100
                            )
                        )

                end
            )

        if not PlaySuccess then

            pcall(
                function()

                    Animation:
                        Destroy()

                end
            )

            CTX.Notify(
                "动作播放失败",
                tostring(
                    PlayError
                ),
                "triangle-alert",
                5
            )

            return false
        end

        ------------------------------------------------
        -- 保存 Track 和 Animation
        ------------------------------------------------

        CTX.EmoteState.CurrentTrack =
            Track

        CTX.EmoteState.CurrentAnimationObject =
            Animation

        ------------------------------------------------
        -- 动作结束以后才销毁 Animation
        ------------------------------------------------

        pcall(
            function()

                Track.Stopped:
                    Once(
                        function()

                            if
                                CTX.EmoteState.CurrentTrack
                                ==
                                Track
                            then

                                CTX.EmoteState.CurrentTrack =
                                    nil
                            end

                            if
                                CTX.EmoteState.CurrentAnimationObject
                                ==
                                Animation
                            then

                                CTX.EmoteState.CurrentAnimationObject =
                                    nil
                            end

                            pcall(
                                function()

                                    Animation:
                                        Destroy()

                                end
                            )

                        end
                    )

            end
        )

        ------------------------------------------------
        -- 二次确认播放
        ------------------------------------------------

        task.delay(
            0.25,
            function()

                if
                    CTX.EmoteState.CurrentTrack
                    ==
                    Track
                    and
                    not Track.IsPlaying
                then

                    pcall(
                        function()

                            Track:
                                Play(
                                    0.05,
                                    1,
                                    math.max(
                                        0.05,
                                        Speed / 100
                                    )
                                )

                        end
                    )
                end

            end
        )

        CTX.Notify(
            "正在播放动作",
            tostring(
                Data.name
            )
            ..
            "\nAnimationId: "
            ..
            tostring(
                AnimationId
            ),
            "person-standing",
            2
        )

        return true
    end

        --------------------------------------------------------
        -- CAPTURE ORIGINAL ANIMATE
        --------------------------------------------------------

        CTX.CaptureOriginalAnimate =
            function()

                CTX.EmoteState.OriginalAnimate =
                    {}

                local Character =
                    LocalPlayer.Character

                local Animate =
                    Character
                    and
                    Character:
                        FindFirstChild(
                            "Animate"
                        )

                if not Animate then

                    return
                end

                for _,
                    Object
                in ipairs(
                    Animate:
                        GetDescendants()
                ) do

                    if
                        Object:IsA(
                            "Animation"
                        )
                    then

                        CTX.EmoteState.OriginalAnimate[
                            Object
                        ] =
                            Object.AnimationId
                    end
                end
            end

        --------------------------------------------------------
        -- RESTORE ORIGINAL PACK
        --------------------------------------------------------

        CTX.RestoreOriginalAnimationPack =
            function()

                CTX.StopCurrentEmote()

                local Restored =
                    0

                for Animation,
                    Id
                in pairs(
                    CTX.EmoteState.OriginalAnimate
                ) do

                    if
                        Animation
                        and
                        Animation.Parent
                    then

                        pcall(
                            function()

                                Animation.AnimationId =
                                    Id
                            end
                        )

                        Restored +=
                            1
                    end
                end

                CTX.EmoteState.CurrentAnimationPack =
                    nil

                local Humanoid =
                    CTX.GetEmoteHumanoid()

                if Humanoid then

                    for _,
                        Track
                    in ipairs(
                        Humanoid:
                            GetPlayingAnimationTracks()
                    ) do

                        pcall(
                            function()

                                Track:
                                    Stop(
                                        0.1
                                    )
                            end
                        )
                    end
                end

                CTX.Notify(
                    "动作包",
                    "已恢复默认动作，共恢复 "
                    ..
                    tostring(
                        Restored
                    )
                    ..
                    " 项",
                    "rotate-ccw",
                    3
                )
            end

        --------------------------------------------------------
        -- RESOLVE BUNDLE
        --------------------------------------------------------

        --------------------------------------------------------
-- RESOLVE BUNDLE V2 FIX
-- 修复 bundledItems 双层结构
--------------------------------------------------------

CTX.ResolveAnimationBundle =
    function(
        BundledItems
    )

        local Mappings =
            {}

        if
            type(BundledItems)
            ~=
            "table"
        then

            return Mappings
        end

        --------------------------------------------------------
        -- IMPORTANT:
        -- bundledItems 是：
        --
        -- {
        --     category = {
        --         assetId,
        --         assetId,
        --     }
        -- }
        --
        -- 原版 7yd7 也是双层循环
        --------------------------------------------------------

        for _,
            AssetIds
        in pairs(
            BundledItems
        ) do

            ----------------------------------------------------
            -- 正常格式：里面还是一个 table
            ----------------------------------------------------

            if
                type(AssetIds)
                ==
                "table"
            then

                for _,
                    AssetId
                in pairs(
                    AssetIds
                ) do

                    local NumericId =
                        tonumber(
                            AssetId
                        )

                    if not NumericId then

                        NumericId =
                            tonumber(
                                tostring(
                                    AssetId
                                ):
                                match(
                                    "%d+"
                                )
                            )
                    end

                    if NumericId then

                        local Success,
                            Objects =
                            pcall(
                                function()

                                    return game:
                                        GetObjects(
                                            "rbxassetid://"
                                            ..
                                            tostring(
                                                NumericId
                                            )
                                        )

                                end
                            )

                        if
                            Success
                            and
                            type(Objects)
                            ==
                            "table"
                        then

                            local function ScanTree(
                                Parent,
                                ParentPath
                            )

                                for _,
                                    Child
                                in ipairs(
                                    Parent:
                                        GetChildren()
                                ) do

                                    local Path =
                                        tostring(
                                            ParentPath
                                            or
                                            Parent.Name
                                        )
                                        ..
                                        "."
                                        ..
                                        Child.Name

                                    if
                                        Child:
                                            IsA(
                                                "Animation"
                                            )
                                    then

                                        local Parts =
                                            string.split(
                                                Path,
                                                "."
                                            )

                                        local Category =
                                            Parts[
                                                math.max(
                                                    1,
                                                    #Parts - 1
                                                )
                                            ]

                                        local Weights =
                                            {}

                                        for _,
                                            WeightChild
                                        in ipairs(
                                            Child:
                                                GetChildren()
                                        ) do

                                            if
                                                WeightChild:
                                                    IsA(
                                                        "NumberValue"
                                                    )
                                                and
                                                WeightChild.Name
                                                ==
                                                "Weight"
                                            then

                                                table.insert(
                                                    Weights,
                                                    WeightChild.Value
                                                )
                                            end
                                        end

                                        table.insert(
                                            Mappings,
                                            {
                                                category =
                                                    Category,

                                                name =
                                                    Child.Name,

                                                animationId =
                                                    Child.AnimationId,

                                                weights =
                                                    Weights,
                                            }
                                        )

                                    elseif
                                        #Child:
                                            GetChildren()
                                        >
                                        0
                                    then

                                        ScanTree(
                                            Child,
                                            Path
                                        )
                                    end
                                end
                            end

                            for _,
                                Object
                            in ipairs(
                                Objects
                            ) do

                                ScanTree(
                                    Object,
                                    Object.Name
                                )

                                pcall(
                                    function()

                                        Object:
                                            Destroy()

                                    end
                                )
                            end
                        end
                    end
                end

            ----------------------------------------------------
            -- 兼容异常数据：直接就是 ID
            ----------------------------------------------------

            else

                local NumericId =
                    tonumber(
                        AssetIds
                    )

                if NumericId then

                    local Success,
                        Objects =
                        pcall(
                            function()

                                return game:
                                    GetObjects(
                                        "rbxassetid://"
                                        ..
                                        tostring(
                                            NumericId
                                        )
                                    )

                            end
                        )

                    if
                        Success
                        and
                        type(Objects)
                        ==
                        "table"
                    then

                        local function ScanTree(
                            Parent,
                            ParentPath
                        )

                            for _,
                                Child
                            in ipairs(
                                Parent:
                                    GetChildren()
                            ) do

                                local Path =
                                    tostring(
                                        ParentPath
                                        or
                                        Parent.Name
                                    )
                                    ..
                                    "."
                                    ..
                                    Child.Name

                                if
                                    Child:
                                        IsA(
                                            "Animation"
                                        )
                                then

                                    local Parts =
                                        string.split(
                                            Path,
                                            "."
                                        )

                                    table.insert(
                                        Mappings,
                                        {
                                            category =
                                                Parts[
                                                    math.max(
                                                        1,
                                                        #Parts - 1
                                                    )
                                                ],

                                            name =
                                                Child.Name,

                                            animationId =
                                                Child.AnimationId,

                                            weights =
                                                {},
                                        }
                                    )

                                elseif
                                    #Child:
                                        GetChildren()
                                    >
                                    0
                                then

                                    ScanTree(
                                        Child,
                                        Path
                                    )
                                end
                            end
                        end

                        for _,
                            Object
                        in ipairs(
                            Objects
                        ) do

                            ScanTree(
                                Object,
                                Object.Name
                            )

                            pcall(
                                function()

                                    Object:
                                        Destroy()

                                end
                            )
                        end
                    end
                end
            end
        end

        return Mappings
    end

        --------------------------------------------------------
        -- APPLY ANIMATION PACK
        --------------------------------------------------------

        --------------------------------------------------------
-- APPLY ANIMATION PACK V2
--------------------------------------------------------

CTX.ApplyAnimationPack =
    function(
        Data
    )

        if
            type(Data)
            ~=
            "table"
            or
            type(Data.bundledItems)
            ~=
            "table"
        then

            CTX.Notify(
                "动作包",
                "动作包数据无效",
                "triangle-alert",
                3
            )

            return false
        end

        local Character =
            LocalPlayer.Character

        if not Character then

            CTX.Notify(
                "动作包",
                "当前角色不存在",
                "triangle-alert",
                3
            )

            return false
        end

        local Humanoid =
            Character:
                FindFirstChildOfClass(
                    "Humanoid"
                )

        local Animate =
            Character:
                FindFirstChild(
                    "Animate"
                )

        if
            not Humanoid
            or
            not Animate
        then

            CTX.Notify(
                "动作包",
                "当前角色没有 Humanoid / Animate",
                "triangle-alert",
                4
            )

            return false
        end

        --------------------------------------------------------
        -- RIG WARNING
        --------------------------------------------------------

        if
            Humanoid.RigType
            ==
            Enum.HumanoidRigType.R6
        then

            CTX.Notify(
                "动作包",
                "当前角色是 R6；商城 Avatar 动作包通常为 R15，R6 下可能无法正常使用",
                "triangle-alert",
                5
            )
        end

        --------------------------------------------------------
        -- SAVE ORIGINAL
        --------------------------------------------------------

        if
            not next(
                CTX.EmoteState.OriginalAnimate
            )
        then

            CTX.CaptureOriginalAnimate()
        end

        CTX.StopCurrentEmote()

        --------------------------------------------------------
        -- RESOLVE
        --------------------------------------------------------

        local Mappings =
            CTX.ResolveAnimationBundle(
                Data.bundledItems
            )

        if
            type(Mappings)
            ~=
            "table"
            or
            #Mappings
            ==
            0
        then

            CTX.Notify(
                "动作包",
                "动作包解析结果为空",
                "triangle-alert",
                5
            )

            warn(
                "[CART3R ANIMATION PACK] zero mappings:",
                Data.name,
                Data.id
            )

            return false
        end

        --------------------------------------------------------
        -- STOP OLD TRACKS
        --------------------------------------------------------

        pcall(
            function()

                for _,
                    Track
                in ipairs(
                    Humanoid:
                        GetPlayingAnimationTracks()
                ) do

                    Track:
                        Stop(
                            0.1
                        )
                end

            end
        )

        --------------------------------------------------------
        -- BUILD CATEGORY MAP
        --------------------------------------------------------

        local CategoryMap =
            {}

        for _,
            Mapping
        in ipairs(
            Mappings
        ) do

            local Category =
                string.lower(
                    tostring(
                        Mapping.category
                        or
                        ""
                    )
                )

            if Category ~= "" then

                if not CategoryMap[
                    Category
                ] then

                    CategoryMap[
                        Category
                    ] =
                        {
                            FolderName =
                                Mapping.category,

                            Items =
                                {},
                        }
                end

                CategoryMap[
                    Category
                ].Items[
                    string.lower(
                        tostring(
                            Mapping.name
                            or
                            ""
                        )
                    )
                ] =
                    Mapping
            end
        end

        local Changed =
            0

        --------------------------------------------------------
        -- APPLY CATEGORIES
        --------------------------------------------------------

        for _,
            CategoryData
        in pairs(
            CategoryMap
        ) do

            local Folder =
                Animate:
                    FindFirstChild(
                        CategoryData.FolderName
                    )

            ----------------------------------------------------
            -- CASE INSENSITIVE FALLBACK
            ----------------------------------------------------

            if not Folder then

                for _,
                    Child
                in ipairs(
                    Animate:
                        GetChildren()
                ) do

                    if
                        string.lower(
                            Child.Name
                        )
                        ==
                        string.lower(
                            tostring(
                                CategoryData.FolderName
                            )
                        )
                    then

                        Folder =
                            Child

                        break
                    end
                end
            end

            if Folder then

                local Remaining =
                    {}

                for Name,
                    Mapping
                in pairs(
                    CategoryData.Items
                ) do

                    Remaining[
                        Name
                    ] =
                        Mapping
                end

                ------------------------------------------------
                -- UPDATE EXISTING
                ------------------------------------------------

                for _,
                    AnimObject
                in ipairs(
                    Folder:
                        GetChildren()
                ) do

                    if
                        AnimObject:
                            IsA(
                                "Animation"
                            )
                    then

                        local Name =
                            string.lower(
                                AnimObject.Name
                            )

                        local Mapping =
                            Remaining[
                                Name
                            ]

                        if Mapping then

                            pcall(
                                function()

                                    AnimObject.AnimationId =
                                        Mapping.animationId

                                    ------------------------------------------------
                                    -- WEIGHTS
                                    ------------------------------------------------

                                    for _,
                                        Child
                                    in ipairs(
                                        AnimObject:
                                            GetChildren()
                                    ) do

                                        if
                                            Child:
                                                IsA(
                                                    "NumberValue"
                                                )
                                            and
                                            Child.Name
                                            ==
                                            "Weight"
                                        then

                                            Child:
                                                Destroy()
                                        end
                                    end

                                    for _,
                                        Weight
                                    in ipairs(
                                        Mapping.weights
                                        or
                                        {}
                                    ) do

                                        local WeightValue =
                                            Instance.new(
                                                "NumberValue"
                                            )

                                        WeightValue.Name =
                                            "Weight"

                                        WeightValue.Value =
                                            tonumber(
                                                Weight
                                            )
                                            or
                                            1

                                        WeightValue.Parent =
                                            AnimObject
                                    end
                                end
                            )

                            Remaining[
                                Name
                            ] =
                                nil

                            Changed +=
                                1
                        end
                    end
                end

                ------------------------------------------------
                -- CREATE MISSING
                ------------------------------------------------

                for _,
                    Mapping
                in pairs(
                    Remaining
                ) do

                    local NewAnimation =
                        Instance.new(
                            "Animation"
                        )

                    NewAnimation.Name =
                        tostring(
                            Mapping.name
                        )

                    NewAnimation.AnimationId =
                        Mapping.animationId

                    for _,
                        Weight
                    in ipairs(
                        Mapping.weights
                        or
                        {}
                    ) do

                        local WeightValue =
                            Instance.new(
                                "NumberValue"
                            )

                        WeightValue.Name =
                            "Weight"

                        WeightValue.Value =
                            tonumber(
                                Weight
                            )
                            or
                            1

                        WeightValue.Parent =
                            NewAnimation
                    end

                    NewAnimation.Parent =
                        Folder

                    Changed +=
                        1
                end
            end
        end

        --------------------------------------------------------
        -- RESTART ANIMATE
        --------------------------------------------------------

        pcall(
            function()

                Animate.Disabled =
                    true

                task.wait()

                Animate.Disabled =
                    false

            end
        )

        CTX.EmoteState.CurrentAnimationPack =
            Data

        if Changed > 0 then

            CTX.Notify(
                "动作包已应用",
                tostring(
                    Data.name
                )
                ..
                "\n已替换 "
                ..
                tostring(
                    Changed
                )
                ..
                " 项",
                "sparkles",
                4
            )

            return true
        end

        CTX.Notify(
            "动作包",
            "解析成功，但当前角色 Animate 没有匹配项目",
            "triangle-alert",
            4
        )

        return false
    end

        --------------------------------------------------------
        -- LOAD EMOTE DATA
        --------------------------------------------------------

        CTX.LoadCART3REmotes =
            function()

                local Data =
                    CTX.EmoteHttpJSON(
                        CTX.EMOTE_DATA_URL
                    )

                local Source =
                    Data
                    and
                    Data.data

                if
                    type(Source)
                    ~=
                    "table"
                then

                    return false
                end

                local Result =
                    {}

                for _,
                    Item
                in pairs(
                    Source
                ) do

                    local Id =
                        tonumber(
                            Item.id
                        )

                    if
                        Id
                        and
                        Id > 0
                    then

                        local Copy =
                            {}

                        for Key,
                            Value
                        in pairs(
                            Item
                        ) do

                            Copy[
                                Key
                            ] =
                                Value
                        end

                        Copy.id =
                            Id

                        Copy.name =
                            tostring(
                                Item.name
                                or
                                (
                                    "Emote_"
                                    ..
                                    Id
                                )
                            )

                        table.insert(
                            Result,
                            Copy
                        )
                    end
                end

                table.sort(
                    Result,

                    function(A, B)

                        return
                            string.lower(
                                A.name
                            )
                            <
                            string.lower(
                                B.name
                            )
                    end
                )

                CTX.EmoteState.Emotes =
                    Result

                CTX.EmoteState.FilteredEmotes =
                    Result

                return true
            end

        --------------------------------------------------------
        -- LOAD ANIMATION PACK DATA
        --------------------------------------------------------

        CTX.LoadCART3RAnimationPacks =
            function()

                local Main =
                    CTX.EmoteHttpJSON(
                        CTX.ANIMATION_DATA_URL
                    )

                local Offsale =
                    CTX.EmoteHttpJSON(
                        CTX.ANIMATION_OFFSALE_URL
                    )

                local Result =
                    {}

                local Seen =
                    {}

                local function AddSource(
                    Source
                )

                    if
                        not Source
                        or
                        type(Source.data)
                        ~=
                        "table"
                    then

                        return
                    end

                    for _,
                        Item
                    in pairs(
                        Source.data
                    ) do

                        local Id =
                            tonumber(
                                Item.id
                            )

                        if
                            Id
                            and
                            Id > 0
                            and
                            not Seen[
                                Id
                            ]
                        then

                            Seen[
                                Id
                            ] =
                                true

                            table.insert(
                                Result,
                                {
                                    id =
                                        Id,

                                    name =
                                        tostring(
                                            Item.name
                                            or
                                            (
                                                "Animation_"
                                                ..
                                                Id
                                            )
                                        ),

                                    bundledItems =
                                        Item.bundledItems,
                                }
                            )
                        end
                    end
                end

                AddSource(
                    Main
                )

                AddSource(
                    Offsale
                )

                table.sort(
                    Result,

                    function(A, B)

                        return
                            string.lower(
                                A.name
                            )
                            <
                            string.lower(
                                B.name
                            )
                    end
                )

                CTX.EmoteState.Animations =
                    Result

                CTX.EmoteState.FilteredAnimations =
                    Result

                return
                    #Result
                    >
                    0
            end

        --------------------------------------------------------
        -- DISPLAY HELPERS
        --------------------------------------------------------

        CTX.BuildEmoteValues =
            function(
                List
            )

                local Values =
                    {}

                CTX.EmoteDisplayMap =
                    {}

                for Index,
                    Data
                in ipairs(
                    List
                    or
                    {}
                ) do

                    local Display =
                        tostring(
                            Index
                        )
                        ..
                        ". "
                        ..
                        tostring(
                            Data.name
                        )

                    if
                        CTX.IsFavoriteEmote(
                            Data.id
                        )
                    then

                        Display =
                            "★ "
                            ..
                            Display
                    end

                    Values[
                        #Values + 1
                    ] =
                        Display

                    CTX.EmoteDisplayMap[
                        Display
                    ] =
                        Data
                end

                if
                    #Values
                    ==
                    0
                then

                    Values =
                        {
                            "无结果"
                        }
                end

                return Values
            end

        CTX.BuildAnimationValues =
            function(
                List
            )

                local Values =
                    {}

                CTX.AnimationDisplayMap =
                    {}

                for Index,
                    Data
                in ipairs(
                    List
                    or
                    {}
                ) do

                    local Display =
                        tostring(
                            Index
                        )
                        ..
                        ". "
                        ..
                        tostring(
                            Data.name
                        )

                    if
                        CTX.IsFavoriteAnimation(
                            Data.id
                        )
                    then

                        Display =
                            "★ "
                            ..
                            Display
                    end

                    Values[
                        #Values + 1
                    ] =
                        Display

                    CTX.AnimationDisplayMap[
                        Display
                    ] =
                        Data
                end

                if
                    #Values
                    ==
                    0
                then

                    Values =
                        {
                            "无结果"
                        }
                end

                return Values
            end

        --------------------------------------------------------
        -- UI
        --------------------------------------------------------

        local EmoteLeft =
            CTX.Tabs.Emotes:
                AddGroupbox({
                    Side = "Left",
                    Name = "动作",
                    Description = "EMOTES",
                    IconName = "person-standing",
                })

        local EmoteRight =
            CTX.Tabs.Emotes:
                AddGroupbox({
                    Side = "Right",
                    Name = "动作包",
                    Description = "ANIMATION PACKS",
                    IconName = "package",
                })

--------------------------------------------------------
-- CART3R ACTION PREVIEW
-- Roblox 商城封面 + 3D 玩家动画预览
--------------------------------------------------------

local Players =
    game:GetService(
        "Players"
    )

--------------------------------------------------------
-- 主预览卡
--------------------------------------------------------

local ActionPreviewCard =
    Instance.new(
        "Frame"
    )

ActionPreviewCard.Name =
    "CART3R_ActionPreviewCard"

ActionPreviewCard.Size =
    UDim2.new(
        1,
        0,
        0,
        CTX.IsMobile
        and
        300
        or
        330
    )

ActionPreviewCard.BackgroundColor3 =
    Color3.fromRGB(
        7,
        7,
        9
    )

ActionPreviewCard.BorderSizePixel =
    0


local ActionPreviewCorner =
    Instance.new(
        "UICorner"
    )

ActionPreviewCorner.CornerRadius =
    UDim.new(
        0,
        9
    )

ActionPreviewCorner.Parent =
    ActionPreviewCard


local ActionPreviewStroke =
    Instance.new(
        "UIStroke"
    )

ActionPreviewStroke.Name =
    "CART3R_ActionPreviewGlow"

ActionPreviewStroke.Color =
    CTX.C.AccentBright

ActionPreviewStroke.Thickness =
    1.35

ActionPreviewStroke.Transparency =
    0.15

ActionPreviewStroke.Parent =
    ActionPreviewCard


--------------------------------------------------------
-- 顶部标题
--------------------------------------------------------

local ActionPreviewTitle =
    Instance.new(
        "TextLabel"
    )

ActionPreviewTitle.BackgroundTransparency =
    1

ActionPreviewTitle.Position =
    UDim2.fromOffset(
        12,
        7
    )

ActionPreviewTitle.Size =
    UDim2.new(
        1,
        -24,
        0,
        22
    )

ActionPreviewTitle.Font =
    Enum.Font.GothamSemibold

ActionPreviewTitle.TextSize =
    13

ActionPreviewTitle.TextXAlignment =
    Enum.TextXAlignment.Left

ActionPreviewTitle.TextColor3 =
    CTX.C.Font

ActionPreviewTitle.Text =
    "动作预览 · 等待选择"

ActionPreviewTitle.Parent =
    ActionPreviewCard


--------------------------------------------------------
-- 商城封面区域
--------------------------------------------------------

local ActionCoverBack =
    Instance.new(
        "Frame"
    )

ActionCoverBack.Name =
    "MarketplaceCover"

ActionCoverBack.Position =
    UDim2.fromOffset(
        10,
        36
    )

ActionCoverBack.Size =
    UDim2.fromOffset(
        88,
        88
    )

ActionCoverBack.BackgroundColor3 =
    Color3.fromRGB(
        18,
        6,
        10
    )

ActionCoverBack.BorderSizePixel =
    0

ActionCoverBack.Parent =
    ActionPreviewCard


local ActionCoverCorner =
    Instance.new(
        "UICorner"
    )

ActionCoverCorner.CornerRadius =
    UDim.new(
        0,
        8
    )

ActionCoverCorner.Parent =
    ActionCoverBack


local ActionCoverStroke =
    Instance.new(
        "UIStroke"
    )

ActionCoverStroke.Color =
    CTX.C.AccentBright

ActionCoverStroke.Thickness =
    1

ActionCoverStroke.Transparency =
    0.35

ActionCoverStroke.Parent =
    ActionCoverBack


--------------------------------------------------------
-- Roblox 商城封面
--------------------------------------------------------

local ActionCoverImage =
    Instance.new(
        "ImageLabel"
    )

ActionCoverImage.Name =
    "RobloxMarketplaceThumbnail"

ActionCoverImage.AnchorPoint =
    Vector2.new(
        0.5,
        0.5
    )

ActionCoverImage.Position =
    UDim2.fromScale(
        0.5,
        0.5
    )

ActionCoverImage.Size =
    UDim2.new(
        1,
        -6,
        1,
        -6
    )

ActionCoverImage.BackgroundTransparency =
    1

ActionCoverImage.BorderSizePixel =
    0

ActionCoverImage.ScaleType =
    Enum.ScaleType.Crop

ActionCoverImage.Image =
    ""

ActionCoverImage.Parent =
    ActionCoverBack


local ActionImageCorner =
    Instance.new(
        "UICorner"
    )

ActionImageCorner.CornerRadius =
    UDim.new(
        0,
        6
    )

ActionImageCorner.Parent =
    ActionCoverImage


--------------------------------------------------------
-- 商城信息
--------------------------------------------------------

local ActionPreviewInfo =
    Instance.new(
        "TextLabel"
    )

ActionPreviewInfo.BackgroundTransparency =
    1

ActionPreviewInfo.Position =
    UDim2.fromOffset(
        110,
        39
    )

ActionPreviewInfo.Size =
    UDim2.new(
        1,
        -120,
        0,
        80
    )

ActionPreviewInfo.Font =
    Enum.Font.Gotham

ActionPreviewInfo.TextSize =
    11

ActionPreviewInfo.TextWrapped =
    true

ActionPreviewInfo.TextXAlignment =
    Enum.TextXAlignment.Left

ActionPreviewInfo.TextYAlignment =
    Enum.TextYAlignment.Top

ActionPreviewInfo.TextColor3 =
    Color3.fromRGB(
        185,
        155,
        163
    )

ActionPreviewInfo.Text =
    "ROBLOX MARKETPLACE\n\n选择一个动作或动作包进行预览"

ActionPreviewInfo.Parent =
    ActionPreviewCard


--------------------------------------------------------
-- 中间分割线
--------------------------------------------------------

local PreviewDivider =
    Instance.new(
        "Frame"
    )

PreviewDivider.Position =
    UDim2.new(
        0,
        10,
        0,
        133
    )

PreviewDivider.Size =
    UDim2.new(
        1,
        -20,
        0,
        1
    )

PreviewDivider.BorderSizePixel =
    0

PreviewDivider.BackgroundColor3 =
    CTX.C.Accent

PreviewDivider.BackgroundTransparency =
    0.58

PreviewDivider.Parent =
    ActionPreviewCard


--------------------------------------------------------
-- 3D Viewport
--------------------------------------------------------

local ActionViewport =
    Instance.new(
        "ViewportFrame"
    )

ActionViewport.Name =
    "CART3R_ActionViewport"

ActionViewport.Position =
    UDim2.fromOffset(
        8,
        142
    )

ActionViewport.Size =
    UDim2.new(
        1,
        -16,
        1,
        -150
    )

ActionViewport.BackgroundColor3 =
    Color3.fromRGB(
        20,
        6,
        10
    )

ActionViewport.BackgroundTransparency =
    0.08

ActionViewport.BorderSizePixel =
    0

ActionViewport.Ambient =
    Color3.fromRGB(
        235,
        205,
        215
    )

ActionViewport.LightColor =
    Color3.fromRGB(
        255,
        255,
        255
    )

ActionViewport.LightDirection =
    Vector3.new(
        -0.8,
        -1,
        -0.6
    )

ActionViewport.Parent =
    ActionPreviewCard

--------------------------------------------------------
-- 3D 模型拖动旋转
-- 手机：手指左右拖
-- 电脑：鼠标左键拖
--------------------------------------------------------

CTX.ActionPreviewRotation =
    CTX.ActionPreviewRotation
    or
    {
        Yaw = 0,
        Pitch = 0,
        Dragging = false,
        LastPosition = nil,
    }


local ActionPreviewRotation =
    CTX.ActionPreviewRotation


--------------------------------------------------------
-- 应用旋转
--------------------------------------------------------

local function UpdateActionPreviewRotation()

    local State =
        CTX.ActionPreviewState

    if not State then
        return
    end

    local Model =
        State.Model

    if
        not Model
        or
        not Model.Parent
    then
        return
    end


    pcall(
        function()

            ------------------------------------------------
            -- 保持人物在原点，只改变角度
            ------------------------------------------------

            Model:
                PivotTo(

                    CFrame.new(
                        0,
                        0,
                        0
                    )

                    *

                    CFrame.Angles(
                        math.rad(
                            ActionPreviewRotation.Pitch
                        ),

                        math.rad(
                            ActionPreviewRotation.Yaw
                        ),

                        0
                    )
                )
        end
    )
end


--------------------------------------------------------
-- 开始拖动
--------------------------------------------------------

ActionViewport.InputBegan:
    Connect(
        function(
            Input
        )

            if
                Input.UserInputType
                ==
                Enum.UserInputType.MouseButton1

                or

                Input.UserInputType
                ==
                Enum.UserInputType.Touch
            then

                ActionPreviewRotation.Dragging =
                    true

                ActionPreviewRotation.LastPosition =
                    Input.Position
            end

        end
    )


--------------------------------------------------------
-- 停止拖动
--------------------------------------------------------

ActionViewport.InputEnded:
    Connect(
        function(
            Input
        )

            if
                Input.UserInputType
                ==
                Enum.UserInputType.MouseButton1

                or

                Input.UserInputType
                ==
                Enum.UserInputType.Touch
            then

                ActionPreviewRotation.Dragging =
                    false

                ActionPreviewRotation.LastPosition =
                    nil
            end

        end
    )


--------------------------------------------------------
-- 拖动旋转
--------------------------------------------------------

local ActionPreviewInputChangedConnection

ActionPreviewInputChangedConnection =
    game:GetService(
        "UserInputService"
    ).InputChanged:
        Connect(
            function(
                Input
            )

                if not ActionPreviewRotation.Dragging then
                    return
                end


                if
                    Input.UserInputType
                    ~=
                    Enum.UserInputType.MouseMovement

                    and

                    Input.UserInputType
                    ~=
                    Enum.UserInputType.Touch
                then

                    return
                end


                local LastPosition =
                    ActionPreviewRotation.LastPosition

                if not LastPosition then

                    ActionPreviewRotation.LastPosition =
                        Input.Position

                    return
                end


                ------------------------------------------------
                -- 计算手指 / 鼠标移动距离
                ------------------------------------------------

                local Delta =
                    Input.Position
                    -
                    LastPosition


                ActionPreviewRotation.LastPosition =
                    Input.Position


                ------------------------------------------------
                -- 左右旋转
                ------------------------------------------------

                ActionPreviewRotation.Yaw =
                    ActionPreviewRotation.Yaw
                    -
                    Delta.X
                    *
                    0.65


                ------------------------------------------------
                -- 上下稍微旋转
                ------------------------------------------------

                ActionPreviewRotation.Pitch =
                    math.clamp(

                        ActionPreviewRotation.Pitch
                        -
                        Delta.Y
                        *
                        0.25,

                        -18,

                        18
                    )


                UpdateActionPreviewRotation()

            end
        )


--------------------------------------------------------
-- 双击 / 双触恢复正面
--------------------------------------------------------

local LastActionPreviewTap =
    0


ActionViewport.InputBegan:
    Connect(
        function(
            Input
        )

            if
                Input.UserInputType
                ~= 
                Enum.UserInputType.MouseButton1

                and

                Input.UserInputType
                ~=
                Enum.UserInputType.Touch
            then

                return
            end


            local Now =
                os.clock()


            if
                Now
                -
                LastActionPreviewTap
                <
                0.30
            then

                ActionPreviewRotation.Yaw =
                    0

                ActionPreviewRotation.Pitch =
                    0


                UpdateActionPreviewRotation()
            end


            LastActionPreviewTap =
                Now

        end
    )

local ActionViewportCorner =
    Instance.new(
        "UICorner"
    )

ActionViewportCorner.CornerRadius =
    UDim.new(
        0,
        7
    )

ActionViewportCorner.Parent =
    ActionViewport


--------------------------------------------------------
-- Viewport 红色边缘
--------------------------------------------------------

local ActionViewportStroke =
    Instance.new(
        "UIStroke"
    )

ActionViewportStroke.Color =
    CTX.C.Accent

ActionViewportStroke.Thickness =
    1

ActionViewportStroke.Transparency =
    0.55

ActionViewportStroke.Parent =
    ActionViewport


--------------------------------------------------------
-- WorldModel
--------------------------------------------------------

local ActionWorld =
    Instance.new(
        "WorldModel"
    )

ActionWorld.Name =
    "CART3R_ActionPreviewWorld"

ActionWorld.Parent =
    ActionViewport


--------------------------------------------------------
-- Camera
--------------------------------------------------------

local ActionCamera =
    Instance.new(
        "Camera"
    )

ActionCamera.Name =
    "CART3R_ActionPreviewCamera"

ActionCamera.FieldOfView =
    30

ActionCamera.Parent =
    ActionViewport

ActionViewport.CurrentCamera =
    ActionCamera


--------------------------------------------------------
-- 状态
--------------------------------------------------------

CTX.ActionPreviewState = {

    Model =
        nil,

    Track =
        nil,

    Generation =
        0,

    CurrentType =
        nil,

    CurrentData =
        nil,
}


--------------------------------------------------------
-- 清理旧预览
--------------------------------------------------------

CTX.ClearActionPreview =
    function()

        local State =
            CTX.ActionPreviewState

        State.Generation =
            State.Generation
            +
            1

        if State.Track then

            pcall(
                function()

                    State.Track:
                        Stop(
                            0
                        )

                end
            )

            State.Track =
                nil
        end


        if State.Model then

            pcall(
                function()

                    State.Model:
                        Destroy()

                end
            )

            State.Model =
                nil
        end


        for _,
            Object
        in ipairs(
            ActionWorld:
                GetChildren()
        ) do

            pcall(
                function()

                    Object:
                        Destroy()

                end
            )
        end
    end


--------------------------------------------------------
-- 创建玩家 R15 预览模型
-- 使用玩家自己的 Avatar 外观
--------------------------------------------------------

CTX.CreateActionPreviewCharacter =
    function()

        CTX.ClearActionPreview()

--------------------------------------------------------
-- 新预览默认恢复正面
--------------------------------------------------------

if CTX.ActionPreviewRotation then

    CTX.ActionPreviewRotation.Yaw =
        0

    CTX.ActionPreviewRotation.Pitch =
        0

    CTX.ActionPreviewRotation.Dragging =
        false

    CTX.ActionPreviewRotation.LastPosition =
        nil
end

        local State =
            CTX.ActionPreviewState


        --------------------------------------------------------
        -- 优先创建玩家自己的 R15 外观
        -- 商城动作 / 动作包基本都以 R15 为主要目标
        --------------------------------------------------------

        local Model =
            nil

        local DescriptionSuccess,
            Description =
            pcall(
                function()

                    return Players:
                        GetHumanoidDescriptionFromUserId(
                            CTX.LocalPlayer.UserId
                        )

                end
            )


        if
            DescriptionSuccess
            and
            Description
        then

            local ModelSuccess,
                CreatedModel =
                pcall(
                    function()

                        return Players:
                            CreateHumanoidModelFromDescription(
                                Description,
                                Enum.HumanoidRigType.R15
                            )

                    end
                )

            if
                ModelSuccess
                and
                CreatedModel
            then

                Model =
                    CreatedModel
            end
        end


        --------------------------------------------------------
        -- 创建失败就复制当前角色
        --------------------------------------------------------

        if not Model then

            local Character =
                CTX.LocalPlayer.Character

            if Character then

                local OldArchivable =
                    Character.Archivable

                Character.Archivable =
                    true


                local Success,
                    Clone =
                    pcall(
                        function()

                            return Character:
                                Clone()

                        end
                    )


                Character.Archivable =
                    OldArchivable


                if Success then

                    Model =
                        Clone
                end
            end
        end


        if not Model then

            ActionPreviewTitle.Text =
                "动作预览 · 无法建立玩家模型"

            return nil
        end


        --------------------------------------------------------
        -- 删除脚本
        --------------------------------------------------------

        for _,
            Object
        in ipairs(
            Model:
                GetDescendants()
        ) do

            if
                Object:IsA(
                    "Script"
                )
                or
                Object:IsA(
                    "LocalScript"
                )
            then

                Object:
                    Destroy()

            elseif
                Object:IsA(
                    "BasePart"
                )
            then

                Object.CanCollide =
                    false

                Object.CanTouch =
                    false

                Object.CanQuery =
                    false

                Object.CastShadow =
                    false

                Object.LocalTransparencyModifier =
                    0

                ------------------------------------------------
                -- 不要全部 Anchored
                -- Motor6D 动画需要身体正常活动
                ------------------------------------------------

                Object.Anchored =
                    false
            end
        end


        --------------------------------------------------------
        -- 只固定 HumanoidRootPart
        --------------------------------------------------------

        local Root =
            Model:
                FindFirstChild(
                    "HumanoidRootPart"
                )


        if Root then

            Root.Anchored =
                true
        end


        --------------------------------------------------------
        -- Humanoid
        --------------------------------------------------------

        local Humanoid =
            Model:
                FindFirstChildOfClass(
                    "Humanoid"
                )


        if not Humanoid then

            Model:
                Destroy()

            return nil
        end


        --------------------------------------------------------
        -- Animator
        --------------------------------------------------------

        local Animator =
            Humanoid:
                FindFirstChildOfClass(
                    "Animator"
                )


        if not Animator then

            Animator =
                Instance.new(
                    "Animator"
                )

            Animator.Parent =
                Humanoid
        end


        Model.Name =
            "CART3R_ActionPreviewCharacter"

        Model.Parent =
            ActionWorld


        State.Model =
            Model


        --------------------------------------------------------
        -- 摆到原点
        --------------------------------------------------------

        pcall(
            function()

                Model:
                    PivotTo(
                        CFrame.new(
                            0,
                            0,
                            0
                        )
                    )

            end
        )


        --------------------------------------------------------
        -- 自动计算镜头
        --------------------------------------------------------

        pcall(
            function()

                local BoxCF,
                    BoxSize =
                    Model:
                        GetBoundingBox()


                local Center =
                    BoxCF.Position


                local Height =
                    math.max(
                        BoxSize.Y,
                        5
                    )


                local Width =
                    math.max(
                        BoxSize.X,
                        BoxSize.Z,
                        2
                    )


                local Distance =
                    math.max(
                        Height
                        *
                        1.15,

                        Width
                        *
                        2.1,

                        6.3
                    )


                ActionCamera.CFrame =
                    CFrame.lookAt(

                        Center
                        +
                        Vector3.new(
                            0,
                            0.15,
                            Distance
                        ),

                        Center
                        +
                        Vector3.new(
                            0,
                            -0.1,
                            0
                        )
                    )

            end
        )


        return
            Model,
            Humanoid,
            Animator
    end


--------------------------------------------------------
-- 在 3D 模型播放指定 AnimationId
--------------------------------------------------------

CTX.PlayActionPreviewAnimation =
    function(
        AnimationId,
        Looped
    )

        if not AnimationId then

            return false
        end


        AnimationId =
            tostring(
                AnimationId
            )


        local NumberId =
            AnimationId:
                match(
                    "%d+"
                )


        if not NumberId then

            return false
        end


        local State =
            CTX.ActionPreviewState


        if
            not State.Model
            or
            not State.Model.Parent
        then

            return false
        end


        local Humanoid =
            State.Model:
                FindFirstChildOfClass(
                    "Humanoid"
                )


        if not Humanoid then

            return false
        end


        local Animator =
            Humanoid:
                FindFirstChildOfClass(
                    "Animator"
                )


        if not Animator then

            Animator =
                Instance.new(
                    "Animator"
                )

            Animator.Parent =
                Humanoid
        end


        --------------------------------------------------------
        -- 停止上一段
        --------------------------------------------------------

        if State.Track then

            pcall(
                function()

                    State.Track:
                        Stop(
                            0.12
                        )

                end
            )

            State.Track =
                nil
        end


        --------------------------------------------------------
        -- Animation
        --------------------------------------------------------

        local Animation =
            Instance.new(
                "Animation"
            )

        Animation.AnimationId =
            "rbxassetid://"
            ..
            NumberId


        local Success,
            Track =
            pcall(
                function()

                    return Animator:
                        LoadAnimation(
                            Animation
                        )

                end
            )


        if
            not Success
            or
            not Track
        then

            Animation:
                Destroy()

            return false
        end


        Track.Priority =
            Enum.AnimationPriority.Action


        Track.Looped =
            Looped
            ~=
            false


        State.Track =
            Track


        pcall(
            function()

                Track:
                    Play(
                        0.12,
                        1,
                        1
                    )

            end
        )


        task.delay(
            1,

            function()

                pcall(
                    function()

                        Animation:
                            Destroy()

                    end
                )

            end
        )


        return true
    end


--------------------------------------------------------
-- 更新商城封面
--------------------------------------------------------

CTX.SetActionPreviewCover =
    function(
        Data,
        PreviewType
    )

        if
            type(Data)
            ~=
            "table"
        then

            ActionCoverImage.Image =
                ""

            return
        end


        local Id =
            tonumber(
                Data.id
            )


        if not Id then

            Id =
                tonumber(
                    tostring(
                        Data.id
                        or
                        ""
                    ):
                    match(
                        "%d+"
                    )
                )
        end


        if not Id then

            ActionCoverImage.Image =
                ""

            return
        end


        --------------------------------------------------------
        -- 动作包 = BundleThumbnail
        --------------------------------------------------------

        if
            PreviewType
            ==
            "AnimationPack"
        then

            ActionCoverImage.Image =
                (
                    "rbxthumb://type=BundleThumbnail&id=%d&w=420&h=420"
                ):
                format(
                    Id
                )

        --------------------------------------------------------
        -- 普通动作 = Asset thumbnail
        --------------------------------------------------------

        else

            ActionCoverImage.Image =
                (
                    "rbxthumb://type=Asset&id=%d&w=420&h=420"
                ):
                format(
                    Id
                )
        end
    end


--------------------------------------------------------
-- 普通动作预览
--------------------------------------------------------

CTX.PreviewCART3REmote =
    function(
        Data
    )

        if
            type(Data)
            ~=
            "table"
        then

            return
        end


        --------------------------------------------------------
        -- 更新封面
        --------------------------------------------------------

        CTX.SetActionPreviewCover(
            Data,
            "Emote"
        )


        ActionPreviewTitle.Text =
            "动作预览 · "
            ..
            tostring(
                Data.name
                or
                "未知动作"
            )


        ActionPreviewInfo.Text =
            "ROBLOX MARKETPLACE"
            ..
            "\n动作"
            ..
            "\nID: "
            ..
            tostring(
                Data.id
                or
                "?"
            )
            ..
            "\n正在解析动画..."


        --------------------------------------------------------
        -- 新预览代数
        --------------------------------------------------------

        CTX.ActionPreviewState.Generation =
            CTX.ActionPreviewState.Generation
            +
            1

        local Generation =
            CTX.ActionPreviewState.Generation


        CTX.ActionPreviewState.CurrentType =
            "Emote"

        CTX.ActionPreviewState.CurrentData =
            Data


        --------------------------------------------------------
        -- 建立角色
        --------------------------------------------------------

        CTX.CreateActionPreviewCharacter()


        -- CreateActionPreviewCharacter 内部会增加 Generation，
        -- 所以这里重新取得最新值

        Generation =
            CTX.ActionPreviewState.Generation


        --------------------------------------------------------
        -- 异步解析真实 AnimationId
        --------------------------------------------------------

        task.spawn(
            function()

                local AnimationId =
                    CTX.ResolveCART3REmoteAnimationId(
                        Data
                    )


                if
                    Generation
                    ~=
                    CTX.ActionPreviewState.Generation
                then

                    return
                end


                if not AnimationId then

                    ActionPreviewInfo.Text =
                        "ROBLOX MARKETPLACE"
                        ..
                        "\n动作"
                        ..
                        "\nID: "
                        ..
                        tostring(
                            Data.id
                        )
                        ..
                        "\n无法取得动画"


                    return
                end


                ActionPreviewInfo.Text =
                    "ROBLOX MARKETPLACE"
                    ..
                    "\n动作"
                    ..
                    "\nID: "
                    ..
                    tostring(
                        Data.id
                    )
                    ..
                    "\nAnimation: "
                    ..
                    tostring(
                        AnimationId
                    )


                CTX.PlayActionPreviewAnimation(
                    AnimationId,
                    true
                )

            end
        )
    end


--------------------------------------------------------
-- 动作包预览
--------------------------------------------------------

CTX.PreviewCART3RAnimationPack =
    function(
        Data
    )

        if
            type(Data)
            ~=
            "table"
        then

            return
        end


        CTX.SetActionPreviewCover(
            Data,
            "AnimationPack"
        )


        ActionPreviewTitle.Text =
            "动作包预览 · "
            ..
            tostring(
                Data.name
                or
                "未知动作包"
            )


        ActionPreviewInfo.Text =
            "ROBLOX MARKETPLACE"
            ..
            "\n动作包"
            ..
            "\nBundle ID: "
            ..
            tostring(
                Data.id
                or
                "?"
            )
            ..
            "\n正在解析动作包..."


        --------------------------------------------------------
        -- 创建预览模型
        --------------------------------------------------------

        CTX.CreateActionPreviewCharacter()


        local Generation =
            CTX.ActionPreviewState.Generation


        CTX.ActionPreviewState.CurrentType =
            "AnimationPack"

        CTX.ActionPreviewState.CurrentData =
            Data


        --------------------------------------------------------
        -- 动作包解析可能稍慢
        --------------------------------------------------------

        task.spawn(
            function()

                local Mappings =
                    CTX.ResolveAnimationBundle(
                        Data.bundledItems
                        or
                        {}
                    )


                if
                    Generation
                    ~=
                    CTX.ActionPreviewState.Generation
                then

                    return
                end


                if
                    type(Mappings)
                    ~=
                    "table"
                    or
                    #Mappings
                    ==
                    0
                then

                    ActionPreviewInfo.Text =
                        "ROBLOX MARKETPLACE"
                        ..
                        "\n动作包"
                        ..
                        "\nBundle ID: "
                        ..
                        tostring(
                            Data.id
                        )
                        ..
                        "\n无法解析动画"


                    return
                end


                ------------------------------------------------
                -- 去除重复 AnimationId
                ------------------------------------------------

                local Animations =
                    {}

                local Added =
                    {}


                for _,
                    Mapping
                in ipairs(
                    Mappings
                ) do

                    local AnimationId =
                        Mapping.animationId


                    if AnimationId then

                        local NumberId =
                            tostring(
                                AnimationId
                            ):
                            match(
                                "%d+"
                            )


                        if
                            NumberId
                            and
                            not Added[
                                NumberId
                            ]
                        then

                            Added[
                                NumberId
                            ] =
                                true


                            table.insert(
                                Animations,
                                {
                                    Id =
                                        NumberId,

                                    Name =
                                        tostring(
                                            Mapping.name
                                            or
                                            Mapping.category
                                            or
                                            "Animation"
                                        ),

                                    Category =
                                        tostring(
                                            Mapping.category
                                            or
                                            ""
                                        ),
                                }
                            )
                        end
                    end
                end


                if
                    #Animations
                    ==
                    0
                then

                    return
                end


                ------------------------------------------------
                -- 优先把 Idle / Walk / Run 放前面
                ------------------------------------------------

                table.sort(
                    Animations,

                    function(
                        A,
                        B
                    )

                        local function Priority(
                            Item
                        )

                            local Name =
                                string.lower(
                                    tostring(
                                        Item.Name
                                        ..
                                        " "
                                        ..
                                        Item.Category
                                    )
                                )


                            if
                                string.find(
                                    Name,
                                    "idle",
                                    1,
                                    true
                                )
                            then

                                return 1
                            end


                            if
                                string.find(
                                    Name,
                                    "walk",
                                    1,
                                    true
                                )
                            then

                                return 2
                            end


                            if
                                string.find(
                                    Name,
                                    "run",
                                    1,
                                    true
                                )
                            then

                                return 3
                            end


                            if
                                string.find(
                                    Name,
                                    "jump",
                                    1,
                                    true
                                )
                            then

                                return 4
                            end


                            return 10
                        end


                        return
                            Priority(A)
                            <
                            Priority(B)

                    end
                )


                ------------------------------------------------
                -- 自动轮播动作包中的动作
                ------------------------------------------------

                local Index =
                    1


                while
                    Generation
                    ==
                    CTX.ActionPreviewState.Generation
                    and
                    CTX.ActionPreviewState.Model
                    and
                    CTX.ActionPreviewState.Model.Parent
                do

                    local Current =
                        Animations[
                            Index
                        ]


                    if not Current then

                        Index =
                            1

                        Current =
                            Animations[
                                1
                            ]
                    end


                    if not Current then

                        break
                    end


                    ActionPreviewInfo.Text =
                        "ROBLOX MARKETPLACE"
                        ..
                        "\n动作包 · "
                        ..
                        tostring(
                            #Animations
                        )
                        ..
                        " 个动作"
                        ..
                        "\nBundle ID: "
                        ..
                        tostring(
                            Data.id
                        )
                        ..
                        "\n预览: "
                        ..
                        tostring(
                            Current.Name
                        )


                    CTX.PlayActionPreviewAnimation(
                        Current.Id,
                        true
                    )


                    ------------------------------------------------
                    -- 每个动作展示 3 秒
                    ------------------------------------------------

                    local Start =
                        os.clock()


                    while
                        os.clock()
                        -
                        Start
                        <
                        3
                    do

                        if
                            Generation
                            ~=
                            CTX.ActionPreviewState.Generation
                        then

                            return
                        end

                        task.wait(
                            0.1
                        )
                    end


                    Index =
                        Index
                        +
                        1


                    if
                        Index
                        >
                        #Animations
                    then

                        Index =
                            1
                    end
                end

            end
        )
    end


--------------------------------------------------------
-- 加入动作栏
--------------------------------------------------------

EmoteLeft:
    AddUIPassthrough(
        "CART3RActionPreview",
        {

            Instance =
                ActionPreviewCard,

            Height =
                CTX.IsMobile
                and
                300
                or
                330,
        }
    )

        --------------------------------------------------------
        -- STATUS
        --------------------------------------------------------

        CTX.EmoteStatusLabel =
            EmoteLeft:
                AddLabel({
                    Text = "状态：正在读取动作...",
                    DoesWrap = true,
                })

        --------------------------------------------------------
        -- SEARCH EMOTE
        --------------------------------------------------------

        EmoteLeft:
            AddInput(
                "EmoteSearch",
                {
                    Text = "搜索动作",
                    Placeholder = "名称或 ID",
                    Default = "",
                    Numeric = false,
                    Finished = false,
                }
            )

        --------------------------------------------------------
        -- EMOTE DROPDOWN
        --------------------------------------------------------

        EmoteLeft:
            AddDropdown(
                "EmoteSelected",
                {
                    Values = {
                        "正在加载..."
                    },

                    Default = 1,
                    Multi = false,
                    Searchable = true,
                    Text = "动作列表",
                }
            )

        --------------------------------------------------------
        -- PLAY
        --------------------------------------------------------

        local EmotePlayButton =
            EmoteLeft:
                AddButton({
                    Text = "播放动作",
                    Icon = "play",

                    Func =
                        function()

                            local Value =
                                Library.Options.EmoteSelected
                                and
                                Library.Options.EmoteSelected.Value

                            local Data =
                                Value
                                and
                                CTX.EmoteDisplayMap[
                                    Value
                                ]

                            if Data then

                                CTX.PlayCART3REmote(
                                    Data
                                )
                            end
                        end,
                })

        --------------------------------------------------------
        -- FAVORITE
        --------------------------------------------------------

        EmotePlayButton:
            AddButton({
                Text = "收藏 / 取消收藏",
                Icon = "star",

                Func =
                    function()

                        local Value =
                            Library.Options.EmoteSelected
                            and
                            Library.Options.EmoteSelected.Value

                        local Data =
                            Value
                            and
                            CTX.EmoteDisplayMap[
                                Value
                            ]

                        if Data then

                            CTX.ToggleEmoteFavorite(
                                Data
                            )
                        end
                    end,
            })

        --------------------------------------------------------
        -- STOP
        --------------------------------------------------------

        EmoteLeft:
            AddButton({
                Text = "停止动作",
                Icon = "square",

                Func =
                    function()

                        CTX.StopCurrentEmote()

                        CTX.Notify(
                            "动作",
                            "已停止当前动作",
                            "square",
                            2
                        )
                    end,
            })

        --------------------------------------------------------
        -- LOOP
        --------------------------------------------------------

        EmoteLeft:
            AddToggle(
                "EmoteLoop",
                {
                    Text = "循环播放",
                    Default = false,
                }
            )

        --------------------------------------------------------
        -- SPEED
        --------------------------------------------------------

        EmoteLeft:
            AddSlider(
                "EmoteSpeed",
                {
                    Text = "动作速度",
                    Default = 100,
                    Min = 25,
                    Max = 300,
                    Rounding = 0,
                    Suffix = "%",
                }
            )

        --------------------------------------------------------
        -- FAVORITES
        --------------------------------------------------------

        EmoteLeft:
            AddDivider(
                "收藏"
            )

        EmoteLeft:
            AddDropdown(
                "EmoteFavoriteSelected",
                {
                    Values = {
                        "暂无收藏"
                    },

                    Default = 1,
                    Multi = false,
                    Searchable = true,
                    Text = "收藏动作",
                }
            )

        EmoteLeft:
            AddButton({
                Text = "播放收藏动作",
                Icon = "star",

                Func =
                    function()

                        local Value =
                            Library.Options.EmoteFavoriteSelected
                            and
                            Library.Options.EmoteFavoriteSelected.Value

                        local Data =
                            CTX.EmoteFavoriteMap
                            and
                            CTX.EmoteFavoriteMap[
                                Value
                            ]

                        if Data then

                            CTX.PlayCART3REmote(
                                Data
                            )
                        end
                    end,
            })

        --------------------------------------------------------
        -- ANIMATION PACK SEARCH
        --------------------------------------------------------

        EmoteRight:
            AddInput(
                "AnimationSearch",
                {
                    Text = "搜索动作包",
                    Placeholder = "例如 Ninja / Zombie / Robot",
                    Default = "",
                    Numeric = false,
                    Finished = false,
                }
            )

        --------------------------------------------------------
        -- PACK LIST
        --------------------------------------------------------

        EmoteRight:
            AddDropdown(
                "AnimationSelected",
                {
                    Values = {
                        "正在加载..."
                    },

                    Default = 1,
                    Multi = false,
                    Searchable = true,
                    Text = "动作包列表",
                }
            )

        --------------------------------------------------------
        -- APPLY PACK
        --------------------------------------------------------

        local ApplyButton =
            EmoteRight:
                AddButton({
                    Text = "应用动作包",
                    Icon = "sparkles",

                    Func =
                        function()

                            local Value =
                                Library.Options.AnimationSelected
                                and
                                Library.Options.AnimationSelected.Value

                            local Data =
                                Value
                                and
                                CTX.AnimationDisplayMap[
                                    Value
                                ]

                            if Data then

                                CTX.ApplyAnimationPack(
                                    Data
                                )
                            end
                        end,
                })

        ApplyButton:
            AddButton({
                Text = "收藏 / 取消收藏",
                Icon = "star",

                Func =
                    function()

                        local Value =
                            Library.Options.AnimationSelected
                            and
                            Library.Options.AnimationSelected.Value

                        local Data =
                            Value
                            and
                            CTX.AnimationDisplayMap[
                                Value
                            ]

                        if Data then

                            CTX.ToggleAnimationFavorite(
                                Data
                            )
                        end
                    end,
            })

        --------------------------------------------------------
        -- RESTORE
        --------------------------------------------------------

        EmoteRight:
            AddButton({
                Text = "恢复默认动作包",
                Icon = "rotate-ccw",

                Func =
                    function()

                        CTX.RestoreOriginalAnimationPack()
                    end,
            })

        --------------------------------------------------------
        -- FAVORITE PACKS
        --------------------------------------------------------

        EmoteRight:
            AddDivider(
                "收藏动作包"
            )

        EmoteRight:
            AddDropdown(
                "AnimationFavoriteSelected",
                {
                    Values = {
                        "暂无收藏"
                    },

                    Default = 1,
                    Multi = false,
                    Searchable = true,
                    Text = "收藏动作包",
                }
            )

        EmoteRight:
            AddButton({
                Text = "应用收藏动作包",
                Icon = "star",

                Func =
                    function()

                        local Value =
                            Library.Options.AnimationFavoriteSelected
                            and
                            Library.Options.AnimationFavoriteSelected.Value

                        local Data =
                            CTX.AnimationFavoriteMap
                            and
                            CTX.AnimationFavoriteMap[
                                Value
                            ]

                        if Data then

                            CTX.ApplyAnimationPack(
                                Data
                            )
                        end
                    end,
            })

        --------------------------------------------------------
        -- REFRESH FAVORITE EMOTE
        --------------------------------------------------------

        CTX.RefreshEmoteFavorites =
            function()

                local Values =
                    {}

                CTX.EmoteFavoriteMap =
                    {}

                for Index,
                    Data
                in ipairs(
                    CTX.EmoteState.FavoriteEmotes
                ) do

                    local Display =
                        "★ "
                        ..
                        tostring(
                            Index
                        )
                        ..
                        ". "
                        ..
                        tostring(
                            Data.name
                        )

                    Values[
                        #Values + 1
                    ] =
                        Display

                    CTX.EmoteFavoriteMap[
                        Display
                    ] =
                        Data
                end

                if
                    #Values
                    ==
                    0
                then

                    Values =
                        {
                            "暂无收藏"
                        }
                end

                local Option =
                    Library.Options.EmoteFavoriteSelected

                if Option then

                    Option:
                        SetValues(
                            Values
                        )

                    Option:
                        SetValue(
                            Values[
                                1
                            ]
                        )
                end
            end

        --------------------------------------------------------
        -- REFRESH FAVORITE PACK
        --------------------------------------------------------

        CTX.RefreshAnimationFavorites =
            function()

                local Values =
                    {}

                CTX.AnimationFavoriteMap =
                    {}

                for Index,
                    Data
                in ipairs(
                    CTX.EmoteState.FavoriteAnimations
                ) do

                    local Display =
                        "★ "
                        ..
                        tostring(
                            Index
                        )
                        ..
                        ". "
                        ..
                        tostring(
                            Data.name
                        )

                    Values[
                        #Values + 1
                    ] =
                        Display

                    CTX.AnimationFavoriteMap[
                        Display
                    ] =
                        Data
                end

                if
                    #Values
                    ==
                    0
                then

                    Values =
                        {
                            "暂无收藏"
                        }
                end

                local Option =
                    Library.Options.AnimationFavoriteSelected

                if Option then

                    Option:
                        SetValues(
                            Values
                        )

                    Option:
                        SetValue(
                            Values[
                                1
                            ]
                        )
                end
            end

--------------------------------------------------------
-- CART3R 3D PREVIEW CALLBACK
--------------------------------------------------------

--------------------------------------------------------
-- 选择普通动作
--------------------------------------------------------

if Library.Options.EmoteSelected then

    Library.Options.EmoteSelected:
        OnChanged(
            function()

                local Value =
                    Library.Options.EmoteSelected.Value

                local Data =
                    Value
                    and
                    CTX.EmoteDisplayMap
                    and
                    CTX.EmoteDisplayMap[
                        Value
                    ]


                if Data then

                    CTX.PreviewCART3REmote(
                        Data
                    )
                end
            end
        )
end


--------------------------------------------------------
-- 选择动作包
--------------------------------------------------------

if Library.Options.AnimationSelected then

    Library.Options.AnimationSelected:
        OnChanged(
            function()

                local Value =
                    Library.Options.AnimationSelected.Value

                local Data =
                    Value
                    and
                    CTX.AnimationDisplayMap
                    and
                    CTX.AnimationDisplayMap[
                        Value
                    ]


                if Data then

                    CTX.PreviewCART3RAnimationPack(
                        Data
                    )
                end
            end
        )
end


--------------------------------------------------------
-- 收藏动作同样支持预览
--------------------------------------------------------

if Library.Options.EmoteFavoriteSelected then

    Library.Options.EmoteFavoriteSelected:
        OnChanged(
            function()

                local Value =
                    Library.Options.EmoteFavoriteSelected.Value

                local Data =
                    CTX.EmoteFavoriteMap
                    and
                    CTX.EmoteFavoriteMap[
                        Value
                    ]


                if Data then

                    CTX.PreviewCART3REmote(
                        Data
                    )
                end
            end
        )
end


--------------------------------------------------------
-- 收藏动作包同样支持预览
--------------------------------------------------------

if Library.Options.AnimationFavoriteSelected then

    Library.Options.AnimationFavoriteSelected:
        OnChanged(
            function()

                local Value =
                    Library.Options.AnimationFavoriteSelected.Value

                local Data =
                    CTX.AnimationFavoriteMap
                    and
                    CTX.AnimationFavoriteMap[
                        Value
                    ]


                if Data then

                    CTX.PreviewCART3RAnimationPack(
                        Data
                    )
                end
            end
        )
end

        --------------------------------------------------------
        -- SEARCH CALLBACK
        --------------------------------------------------------

        if Library.Options.EmoteSearch then

            Library.Options.EmoteSearch:
                OnChanged(
                    function()

                        local Query =
                            string.lower(
                                tostring(
                                    Library.Options.EmoteSearch.Value
                                    or
                                    ""
                                )
                            )

                        local Filtered =
                            {}

                        for _,
                            Data
                        in ipairs(
                            CTX.EmoteState.Emotes
                        ) do

                            if
                                Query == ""
                                or
                                string.find(
                                    string.lower(
                                        Data.name
                                    ),
                                    Query,
                                    1,
                                    true
                                )
                                or
                                string.find(
                                    tostring(
                                        Data.id
                                    ),
                                    Query,
                                    1,
                                    true
                                )
                            then

                                table.insert(
                                    Filtered,
                                    Data
                                )
                            end
                        end

                        CTX.EmoteState.FilteredEmotes =
                            Filtered

                        local Values =
                            CTX.BuildEmoteValues(
                                Filtered
                            )

                        Library.Options.EmoteSelected:
                            SetValues(
                                Values
                            )

                        Library.Options.EmoteSelected:
                            SetValue(
                                Values[
                                    1
                                ]
                            )
                    end
                )
        end

        if Library.Options.AnimationSearch then

            Library.Options.AnimationSearch:
                OnChanged(
                    function()

                        local Query =
                            string.lower(
                                tostring(
                                    Library.Options.AnimationSearch.Value
                                    or
                                    ""
                                )
                            )

                        local Filtered =
                            {}

                        for _,
                            Data
                        in ipairs(
                            CTX.EmoteState.Animations
                        ) do

                            if
                                Query == ""
                                or
                                string.find(
                                    string.lower(
                                        Data.name
                                    ),
                                    Query,
                                    1,
                                    true
                                )
                                or
                                string.find(
                                    tostring(
                                        Data.id
                                    ),
                                    Query,
                                    1,
                                    true
                                )
                            then

                                table.insert(
                                    Filtered,
                                    Data
                                )
                            end
                        end

                        CTX.EmoteState.FilteredAnimations =
                            Filtered

                        local Values =
                            CTX.BuildAnimationValues(
                                Filtered
                            )

                        Library.Options.AnimationSelected:
                            SetValues(
                                Values
                            )

                        Library.Options.AnimationSelected:
                            SetValue(
                                Values[
                                    1
                                ]
                            )
                    end
                )
        end

        --------------------------------------------------------
        -- SPEED LIVE UPDATE
        --------------------------------------------------------

        if Library.Options.EmoteSpeed then

            Library.Options.EmoteSpeed:
                OnChanged(
                    function()

                        local Track =
                            CTX.EmoteState.CurrentTrack

                        if Track then

                            local Speed =
                                tonumber(
                                    Library.Options.EmoteSpeed.Value
                                )
                                or
                                100

                            pcall(
                                function()

                                    Track:
                                        AdjustSpeed(
                                            Speed / 100
                                        )
                                end
                            )
                        end
                    end
                )
        end

        --------------------------------------------------------
        -- CHARACTER RESPAWN
        --------------------------------------------------------

        CTX.EmoteCharacterAddedConnection =
            LocalPlayer.CharacterAdded:
                Connect(
                    function()

                        CTX.EmoteState.CurrentTrack =
                            nil

                        CTX.EmoteState.OriginalAnimate =
                            {}

                        task.wait(
                            1
                        )

                        CTX.CaptureOriginalAnimate()
                    end
                )

        --------------------------------------------------------
        -- INITIAL LOAD
        --------------------------------------------------------

        task.spawn(
            function()

                CTX.EmoteStatusLabel:
                    SetText(
                        "状态：正在加载动作..."
                    )

                local EmoteSuccess =
                    CTX.LoadCART3REmotes()

                if EmoteSuccess then

                    local Values =
                        CTX.BuildEmoteValues(
                            CTX.EmoteState.Emotes
                        )

                    Library.Options.EmoteSelected:
                        SetValues(
                            Values
                        )

                    Library.Options.EmoteSelected:
                        SetValue(
                            Values[
                                1
                            ]
                        )
                end

                CTX.EmoteStatusLabel:
                    SetText(
                        "状态：正在加载动作包..."
                    )

                local AnimationSuccess =
                    CTX.LoadCART3RAnimationPacks()

                if AnimationSuccess then

                    local Values =
                        CTX.BuildAnimationValues(
                            CTX.EmoteState.Animations
                        )

                    Library.Options.AnimationSelected:
                        SetValues(
                            Values
                        )

                    Library.Options.AnimationSelected:
                        SetValue(
                            Values[
                                1
                            ]
                        )
                end

                CTX.RefreshEmoteFavorites()

                CTX.RefreshAnimationFavorites()

                CTX.CaptureOriginalAnimate()

                CTX.EmoteStatusLabel:
                    SetText(
                        "状态：动作 "
                        ..
                        tostring(
                            #CTX.EmoteState.Emotes
                        )
                        ..
                        " • 动作包 "
                        ..
                        tostring(
                            #CTX.EmoteState.Animations
                        )
                    )

                CTX.Notify(
                    "CART3R 动作",
                    "动作系统加载完成",
                    "person-standing",
                    3
                )
            end
        )

        print(
            "[CART3R] Emote system ready"
        )
    end
)

--============================================================
-- MUSIC CORE V12
-- LUMA NETEASE MUSIC / CART3R OBSIDIAN STYLE
--============================================================

CART3R_Module(
    "MUSIC CORE",

    function()

        local Library = CTX.Library
        local HttpService = CTX.HttpService
        local SoundService = CTX.SoundService

        --------------------------------------------------------
        -- STATE
        --------------------------------------------------------

        CTX.MusicState = {
            Playing = false,
            Paused = false,

            Loading = false,
            Loaded = false,

            WantsPlay = false,
            Ended = false,
            Looping = false,

            CurrentTitle = "暂无歌曲",
            CurrentUploader = "",
            CurrentVideoId = nil,
            CurrentFile = nil,

            CurrentInstance = "网易云 / LUMA",

            SearchResults = {},
            SearchMap = {},

            Queue = {},
            QueueIndex = 0,

            Duration = 0,
        }

        CTX.MusicPlayGeneration =
            CTX.MusicPlayGeneration
            or
            0

        CTX.MusicSearchGeneration = 0
        CTX.MusicSeekUpdating = false

        CTX.MUSIC_API =
            "https://music.163.com"

        CTX.MUSIC_CACHE_FOLDER =
            "CART3R/music"

        CTX.MusicAssetCache = {}
        CTX.MusicCoverCache = {}

        --------------------------------------------------------
        -- EXECUTOR
        --------------------------------------------------------

        CTX.GetExecutorRequest =
            function()

                if type(request) == "function" then
                    return request
                end

                if type(http_request) == "function" then
                    return http_request
                end

                if
                    type(syn) == "table"
                    and
                    type(syn.request) == "function"
                then
                    return syn.request
                end

                if
                    type(http) == "table"
                    and
                    type(http.request) == "function"
                then
                    return http.request
                end

                return nil
            end

        CTX.GetCustomAssetFunction =
            function()

                if type(getcustomasset) == "function" then
                    return getcustomasset
                end

                if type(getsynasset) == "function" then
                    return getsynasset
                end

                return nil
            end

        --------------------------------------------------------
        -- MUSIC FOLDER
        --------------------------------------------------------

        CTX.EnsureMusicFolder =
            function()

                if type(writefile) ~= "function" then
                    return false
                end

                if
                    type(isfolder) == "function"
                    and
                    type(makefolder) == "function"
                then

                    if not isfolder("CART3R") then
                        pcall(
                            makefolder,
                            "CART3R"
                        )
                    end

                    if
                        not isfolder(
                            CTX.MUSIC_CACHE_FOLDER
                        )
                    then

                        pcall(
                            makefolder,
                            CTX.MUSIC_CACHE_FOLDER
                        )
                    end

                    return
                        isfolder(
                            CTX.MUSIC_CACHE_FOLDER
                        )
                end

                return true
            end

        CTX.EnsureMusicFolder()

--------------------------------------------------------
        -- FAVORITES / 音乐收藏
        --------------------------------------------------------

        CTX.MUSIC_FAVORITES_FILE =
            "CART3R/music-favorites.json"

        CTX.MusicFavorites = {}
        CTX.MusicFavoriteMap = {}

        --------------------------------------------------------
        -- 保存收藏
        --------------------------------------------------------

        CTX.SaveMusicFavorites =
            function()

                if type(writefile) ~= "function" then
                    return
                end

                CTX.EnsureMusicFolder()

                local Success, Data =
                    pcall(
                        function()
                            return HttpService:JSONEncode(
                                CTX.MusicFavorites
                            )
                        end
                    )

                if Success then
                    pcall(
                        writefile,
                        CTX.MUSIC_FAVORITES_FILE,
                        Data
                    )
                end
            end

        --------------------------------------------------------
        -- 读取收藏
        --------------------------------------------------------

        CTX.LoadMusicFavorites =
            function()

                CTX.MusicFavorites = {}

                if
                    type(readfile) ~= "function"
                    or
                    type(isfile) ~= "function"
                then
                    return
                end

                if
                    not isfile(
                        CTX.MUSIC_FAVORITES_FILE
                    )
                then
                    return
                end

                local Success, Data =
                    pcall(
                        function()

                            return
                                HttpService:JSONDecode(
                                    readfile(
                                        CTX.MUSIC_FAVORITES_FILE
                                    )
                                )
                        end
                    )

                if
                    Success
                    and
                    type(Data) == "table"
                then
                    CTX.MusicFavorites = Data
                end
            end

        --------------------------------------------------------
        -- 刷新收藏列表
        --------------------------------------------------------

        CTX.RefreshMusicFavorites =
            function()

                CTX.MusicFavoriteMap = {}

                local Values = {}

                for Index, Song
                in ipairs(CTX.MusicFavorites)
                do

                    local Name =
                        tostring(
                            Song.name
                            or
                            "未知歌曲"
                        )

                    local Artist =
                        tostring(
                            Song.artist
                            or
                            ""
                        )

                    local Display =
                        tostring(Index)
                        ..
                        ". "
                        ..
                        Name

                    if Artist ~= "" then
                        Display =
                            Display
                            ..
                            " • "
                            ..
                            Artist
                    end

                    Values[#Values + 1] =
                        Display

                    CTX.MusicFavoriteMap[
                        Display
                    ] =
                        Song
                end

                local Option =
                    Library.Options.MusicFavoriteList

                if Option then

                    if #Values == 0 then

                        Option:SetValues({
                            "暂无收藏"
                        })

                        Option:SetValue(
                            "暂无收藏"
                        )

                    else

                        Option:SetValues(
                            Values
                        )

                        Option:SetValue(
                            Values[1]
                        )
                    end
                end
            end

        --------------------------------------------------------
        -- 收藏当前歌曲
        --------------------------------------------------------

        CTX.AddCurrentMusicFavorite =
            function()

                local ID =
                    CTX.MusicState.CurrentVideoId

                if not ID then

                    CTX.Notify(
                        "音乐收藏",
                        "当前没有正在播放的歌曲",
                        "info",
                        3
                    )

                    return
                end

                ID = tostring(ID)

                ------------------------------------------------
                -- 防止重复收藏
                ------------------------------------------------

                for _, Song
                in ipairs(CTX.MusicFavorites)
                do

                    if
                        tostring(Song.id)
                        ==
                        ID
                    then

                        CTX.Notify(
                            "音乐收藏",
                            "这首歌已经收藏过了",
                            "info",
                            3
                        )

                        return
                    end
                end

                table.insert(
                    CTX.MusicFavorites,
                    {
                        id = ID,

                        name =
                            CTX.MusicState.CurrentTitle
                            or
                            "网易云歌曲",

                        artist =
                            CTX.MusicState.CurrentUploader
                            or
                            "",

                        duration =
                            CTX.MusicState.Duration
                            or
                            0,
                    }
                )

                CTX.SaveMusicFavorites()
                CTX.RefreshMusicFavorites()

                CTX.Notify(
                    "收藏成功",
                    CTX.MusicState.CurrentTitle
                    or
                    "歌曲",
                    "heart",
                    3
                )
            end

        --------------------------------------------------------
        -- 删除收藏
        --------------------------------------------------------

        CTX.RemoveSelectedMusicFavorite =
            function()

                local Option =
                    Library.Options.MusicFavoriteList

                local Selected =
                    Option
                    and
                    Option.Value

                local Target =
                    Selected
                    and
                    CTX.MusicFavoriteMap[
                        Selected
                    ]

                if not Target then

                    CTX.Notify(
                        "音乐收藏",
                        "请先选择收藏歌曲",
                        "info",
                        3
                    )

                    return
                end

                for Index, Song
                in ipairs(CTX.MusicFavorites)
                do

                    if
                        tostring(Song.id)
                        ==
                        tostring(Target.id)
                    then

                        table.remove(
                            CTX.MusicFavorites,
                            Index
                        )

                        break
                    end
                end

                CTX.SaveMusicFavorites()
                CTX.RefreshMusicFavorites()

                CTX.Notify(
                    "音乐收藏",
                    "已取消收藏",
                    "trash",
                    2
                )
            end

        CTX.LoadMusicFavorites()



        --------------------------------------------------------
        -- SOUND
        --------------------------------------------------------

        local OldSound =
            SoundService:
                FindFirstChild(
                    "CART3R_MUSIC_V12"
                )
            or
            SoundService:
                FindFirstChild(
                    "CART3R_MUSIC_V11"
                )
            or
            SoundService:
                FindFirstChild(
                    "LumaLocalMusic"
                )

        if OldSound then

            pcall(
                function()

                    OldSound:
                        Stop()

                    OldSound:
                        Destroy()

                end
            )

        end

        CTX.MusicSound =
            Instance.new(
                "Sound"
            )

        CTX.MusicSound.Name =
            "CART3R_MUSIC_V12"

        CTX.MusicSound.Volume =
            0.7

        CTX.MusicSound.Looped =
            false

        CTX.MusicSound.Parent =
            SoundService

        --------------------------------------------------------
        -- FORMAT
        --------------------------------------------------------

        CTX.FormatMusicDuration =
            function(Seconds)

                Seconds =
                    math.max(
                        0,
                        math.floor(
                            tonumber(Seconds)
                            or
                            0
                        )
                    )

                return
                    string.format(
                        "%02d:%02d",
                        math.floor(
                            Seconds / 60
                        ),
                        Seconds % 60
                    )
            end

        --------------------------------------------------------
        -- STATUS
        --------------------------------------------------------

        CTX.SetMusicStatus =
            function(Value)

                if
                    CTX.MusicStatusLabel
                    and
                    CTX.MusicStatusLabel.SetText
                then

                    pcall(
                        function()

                            CTX.MusicStatusLabel:
                                SetText(
                                    tostring(Value)
                                )

                        end
                    )

                end

                if
                    CTX.MusicNowPlayingLabel
                    and
                    CTX.MusicNowPlayingLabel.SetText
                then

                    local Title =
                        CTX.MusicState.CurrentTitle
                        or
                        "暂无歌曲"

                    local Artist =
                        CTX.MusicState.CurrentUploader
                        or
                        ""

                    local Display =
                        Title

                    if Artist ~= "" then

                        Display =
                            Display
                            ..
                            "\n"
                            ..
                            Artist

                    end

                    pcall(
                        function()

                            CTX.MusicNowPlayingLabel:
                                SetText(
                                    Display
                                )

                        end
                    )

                end
            end

        --------------------------------------------------------
        -- HTTP
        -- 来自 LUMA 音乐核心
        --------------------------------------------------------

        CTX.MusicHttp =
            function(
                URL,
                Binary,
                Method,
                Body
            )

                local Request =
                    CTX.GetExecutorRequest()

                if type(Request) == "function" then

                    local Options = {
                        Url = URL,

                        Method =
                            Method
                            or
                            "GET",

                        Headers = {

                            ["Referer"] =
                                "https://music.163.com/",

                            ["Accept"] =
                                Binary
                                and
                                "*/*"
                                or
                                "application/json, text/plain, */*",

                            ["User-Agent"] =
                                "Mozilla/5.0 (Linux; Android 13) AppleWebKit/537.36 Chrome/120.0.0.0 Mobile Safari/537.36",
                        },
                    }

                    if Body then

                        Options.Body =
                            Body

                        Options.Headers[
                            "Content-Type"
                        ] =
                            "application/x-www-form-urlencoded"

                    end

                    local Success,
                        Response =
                        pcall(
                            Request,
                            Options
                        )

                    local Status =
                        Success
                        and
                        type(Response) == "table"
                        and
                        tonumber(
                            Response.StatusCode
                            or
                            Response.Status
                        )

                    local Content =
                        Success
                        and
                        type(Response) == "table"
                        and
                        (
                            Response.Body
                            or
                            Response.body
                        )

                    if
                        (
                            not Status
                            or
                            (
                                Status >= 200
                                and
                                Status < 300
                            )
                        )
                        and
                        type(Content) == "string"
                        and
                        #Content > 0
                    then

                        return Content

                    end

                    if
                        (
                            not Method
                            or
                            Method == "GET"
                        )
                        and
                        not Binary
                    then

                        local FallbackSuccess,
                            FallbackBody =
                            pcall(
                                function()

                                    return
                                        game:
                                            HttpGet(
                                                URL
                                            )

                                end
                            )

                        if
                            FallbackSuccess
                            and
                            type(FallbackBody) == "string"
                            and
                            #FallbackBody > 0
                        then

                            return
                                FallbackBody

                        end

                    end

                    error(
                        Status
                        and
                        (
                            "HTTP "
                            ..
                            tostring(Status)
                        )
                        or
                        "HTTP 请求失败",
                        0
                    )
                end

                if not Binary then

                    local Success,
                        Result =
                        pcall(
                            function()

                                return
                                    game:
                                        HttpGet(
                                            URL
                                        )

                            end
                        )

                    if
                        Success
                        and
                        type(Result) == "string"
                        and
                        #Result > 0
                    then

                        return Result

                    end

                end

                error(
                    Binary
                    and
                    "当前执行器没有音频下载请求能力"
                    or
                    "当前执行器没有 HTTP 请求能力",
                    0
                )
            end

        --------------------------------------------------------
        -- JSON
        --------------------------------------------------------

        CTX.MusicJson =
            function(
                Path,
                Method,
                Payload
            )

                local URL

                if
                    string.match(
                        Path,
                        "^https://"
                    )
                then

                    URL =
                        Path

                else

                    URL =
                        CTX.MUSIC_API
                        ..
                        Path

                end

                local Body =
                    CTX.MusicHttp(
                        URL,
                        false,
                        Method,
                        Payload
                    )

                local Success,
                    Data =
                    pcall(
                        function()

                            return
                                HttpService:
                                    JSONDecode(
                                        Body
                                    )

                        end
                    )

                if
                    not Success
                    or
                    type(Data) ~= "table"
                then

                    error(
                        "网易云返回了非 JSON 内容",
                        0
                    )

                end

                if
                    Data.code
                    and
                    tonumber(Data.code) ~= 200
                then

                    error(
                        "网易云接口状态 "
                        ..
                        tostring(
                            Data.code
                        ),
                        0
                    )

                end

                return Data
            end

        --------------------------------------------------------
        -- NORMALIZE
        --------------------------------------------------------

        CTX.NormalizeNeteaseSong =
            function(Song)

                local Artists = {}

                for _,
                    Artist
                in ipairs(
                    Song.artists
                    or
                    Song.ar
                    or
                    {}
                ) do

                    Artists[
                        #Artists + 1
                    ] =
                        Artist.name
                        or
                        ""

                end

                local Album =
                    Song.album
                    or
                    Song.al
                    or
                    {}

                return {

                    id =
                        tostring(
                            Song.id
                        ),

                    name =
                        Song.name
                        or
                        "未命名歌曲",

                    artist =
                        table.concat(
                            Artists,
                            " / "
                        ),

                    cover =
                        Album.picUrl
                        or
                        Album.blurPicUrl,

                    duration =
                        (
                            tonumber(
                                Song.duration
                                or
                                Song.dt
                            )
                            or
                            0
                        )
                        /
                        1000,
                }
            end

        --------------------------------------------------------
        -- SAVE FILE
        --------------------------------------------------------

        CTX.SaveMusicBinary =
            function(
                Name,
                Bytes
            )

                local AssetFunction =
                    CTX.GetCustomAssetFunction()

                if
                    type(writefile)
                    ~=
                    "function"
                then

                    error(
                        "当前执行器不支持 writefile",
                        0
                    )

                end

                if
                    type(AssetFunction)
                    ~=
                    "function"
                then

                    error(
                        "当前执行器不支持 getcustomasset / getsynasset",
                        0
                    )

                end

                CTX.EnsureMusicFolder()

                local Path =
                    CTX.MUSIC_CACHE_FOLDER
                    ..
                    "/"
                    ..
                    Name

                writefile(
                    Path,
                    Bytes
                )

                return
                    AssetFunction(
                        Path
                    ),
                    Path
            end

        --------------------------------------------------------
        -- COVER
        -- LUMA 专辑封面
        --------------------------------------------------------

        CTX.SetMusicCoverAsset =
            function(Asset)

                if
                    not CTX.MusicCoverImage
                then
                    return
                end

                pcall(
                    function()

                        if
                            CTX.MusicCoverImage.SetImage
                        then

                            CTX.MusicCoverImage:
                                SetImage(
                                    Asset
                                )

                        elseif
                            CTX.MusicCoverImage.Image
                            ~=
                            nil
                        then

                            CTX.MusicCoverImage.Image =
                                Asset

                        end

                    end
                )
            end

        CTX.LoadMusicCover =
            function(
                URL,
                Generation,
                SongId
            )

                CTX.SetMusicCoverAsset(
                    ""
                )

                if
                    type(URL) ~= "string"
                    or
                    URL == ""
                then
                    return
                end

                task.spawn(
                    function()

                        local Success,
                            Asset =
                            pcall(
                                function()

                                    if
                                        CTX.MusicCoverCache[
                                            URL
                                        ]
                                    then

                                        return
                                            CTX.MusicCoverCache[
                                                URL
                                            ]
                                    end

                                    local CoverURL =
                                        URL:
                                            gsub(
                                                "^http:",
                                                "https:"
                                            )

                                    CoverURL =
                                        CoverURL
                                        ..
                                        (
                                            CoverURL:
                                                find(
                                                    "?",
                                                    1,
                                                    true
                                                )
                                            and
                                            "&"
                                            or
                                            "?"
                                        )
                                        ..
                                        "param=256y256"

                                    local Bytes =
                                        CTX.MusicHttp(
                                            CoverURL,
                                            true
                                        )

                                    if
                                        Generation
                                        ~=
                                        CTX.MusicPlayGeneration
                                    then
                                        return nil
                                    end

                                    local Extension

                                    if
                                        Bytes:
                                            sub(
                                                1,
                                                8
                                            )
                                        ==
                                        "\137PNG\13\10\26\10"
                                    then

                                        Extension =
                                            "png"

                                    elseif
                                        Bytes:
                                            sub(
                                                1,
                                                2
                                            )
                                        ==
                                        "\255\216"
                                    then

                                        Extension =
                                            "jpg"

                                    else

                                        error(
                                            "封面格式无效",
                                            0
                                        )

                                    end

                                    local SavedAsset =
                                        CTX.SaveMusicBinary(
                                            "cover-"
                                            ..
                                            tostring(
                                                SongId
                                                or
                                                Generation
                                            )
                                            ..
                                            "."
                                            ..
                                            Extension,

                                            Bytes
                                        )

                                    CTX.MusicCoverCache[
                                        URL
                                    ] =
                                        SavedAsset

                                    return
                                        SavedAsset

                                end
                            )

                        if
                            Success
                            and
                            Asset
                            and
                            Generation
                            ==
                            CTX.MusicPlayGeneration
                        then

                            CTX.SetMusicCoverAsset(
                                Asset
                            )

                        end

                    end
                )
            end

        --------------------------------------------------------
        -- SEARCH NETEASE
        --------------------------------------------------------

        CTX.SearchNeteaseMusic =
            function(Query)

                Query =
                    tostring(
                        Query
                        or
                        ""
                    ):
                    match(
                        "^%s*(.-)%s*$"
                    )

                if Query == "" then
                    return {}
                end

                local CacheBust =
    tostring(
        math.floor(
            os.clock()
            *
            100000
        )
    )

local Params =
    "s="
    ..
    HttpService:
        UrlEncode(
            Query
        )
    ..
    "&type=1&offset=0&limit=15&total=true"
    ..
    "&_="
    ..
    CacheBust

                local Candidates = {

                    {
                        "/api/search/get?"
                        ..
                        Params
                    },

                    {
                        "/api/cloudsearch/pc?"
                        ..
                        Params
                    },

                    {
                        "/api/search/get/web?"
                        ..
                        Params
                    },

                    {
                        "/api/search/get",
                        "POST",
                        Params
                    },
                }

                local LastError =
                    "未知错误"

                for _,
                    Candidate
                in ipairs(
                    Candidates
                ) do

                    local Success,
                        Data =
                        pcall(
                            CTX.MusicJson,
                            Candidate[1],
                            Candidate[2],
                            Candidate[3]
                        )

                    if Success then

                        local Source =
                            Data.result
                            and
                            Data.result.songs

                        if
                            type(Source)
                            ==
                            "table"
                        then

                            local Results = {}

                            for _,
                                Song
                            in ipairs(
                                Source
                            ) do

                                Results[
                                    #Results + 1
                                ] =
                                    CTX.NormalizeNeteaseSong(
                                        Song
                                    )

                            end

                            return Results
                        end

                        if
                            Data.result
                            and
                            tonumber(
                                Data.result.songCount
                            )
                            ==
                            0
                        then

                            return {}

                        end

                        LastError =
                            "搜索接口没有返回歌曲"

                    else

                        LastError =
                            tostring(
                                Data
                            )

                    end

                    task.wait(
                        0.2
                    )
                end

                error(
                    "网易云搜索失败："
                    ..
                    tostring(
                        LastError
                    ),
                    0
                )
            end

        --------------------------------------------------------
        -- PLAY SONG
        --------------------------------------------------------

        CTX.PlayNeteaseResult =
    function(
        Result,
        Index
    )

        if
            not Result
            or
            not Result.id
        then
            return
        end

        -- 切换网易云音乐后，不再认为当前是 Roblox 音乐
        CTX.CurrentRobloxMusicId = nil

        CTX.MusicPlayGeneration += 1

                local Generation =
                    CTX.MusicPlayGeneration

                if Index then

                    CTX.MusicState.QueueIndex =
                        Index

                end

                CTX.MusicState.Loading =
                    true

                CTX.MusicState.Loaded =
                    false

                CTX.MusicState.WantsPlay =
                    true

                CTX.MusicState.Ended =
                    false

                CTX.MusicState.Playing =
                    false

                CTX.MusicState.CurrentTitle =
                    Result.name
                    or
                    "网易云歌曲"

                CTX.MusicState.CurrentUploader =
                    Result.artist
                    or
                    ""

                CTX.MusicState.CurrentVideoId =
                    tostring(
                        Result.id
                    )

                CTX.MusicState.CurrentInstance =
                    "网易云 / LUMA"

                CTX.MusicState.Duration =
                    tonumber(
                        Result.duration
                    )
                    or
                    0

                pcall(
                    function()

                        CTX.MusicSound:
                            Stop()

                    end
                )

                CTX.MusicSound.SoundId =
                    ""

                CTX.SetMusicCoverAsset(
                    ""
                )

                CTX.SetMusicStatus(
                    "状态：正在获取歌曲信息..."
                )

                task.spawn(
                    function()

                        local Success,
                            ErrorMessage =
                            pcall(
                                function()

                                    ------------------------------------------------
                                    -- SONG DETAIL
                                    ------------------------------------------------

                                    local Detail =
                                        CTX.MusicJson(
                                            "/api/song/detail/?id="
                                            ..
                                            tostring(
                                                Result.id
                                            )
                                            ..
                                            "&ids=%5B"
                                            ..
                                            tostring(
                                                Result.id
                                            )
                                            ..
                                            "%5D"
                                        )

                                    if
                                        Generation
                                        ~=
                                        CTX.MusicPlayGeneration
                                    then
                                        return
                                    end

                                    if
                                        Detail.songs
                                        and
                                        Detail.songs[1]
                                    then

                                        Result =
                                            CTX.NormalizeNeteaseSong(
                                                Detail.songs[1]
                                            )

                                    end

                                    CTX.MusicState.CurrentTitle =
                                        Result.name

                                    CTX.MusicState.CurrentUploader =
                                        Result.artist

                                    CTX.MusicState.Duration =
                                        tonumber(
                                            Result.duration
                                        )
                                        or
                                        0

                                    CTX.SetMusicStatus(
                                        "状态：正在获取封面..."
                                    )

                                    CTX.LoadMusicCover(
                                        Result.cover,
                                        Generation,
                                        Result.id
                                    )

                                    ------------------------------------------------
                                    -- AUDIO URL
                                    ------------------------------------------------

                                    CTX.SetMusicStatus(
                                        "状态：正在获取可播放音源..."
                                    )

                                    local Data =
                                        CTX.MusicJson(
                                            "/api/song/enhance/player/url?ids=%5B"
                                            ..
                                            tostring(
                                                Result.id
                                            )
                                            ..
                                            "%5D&br=128000"
                                        )

                                    if
                                        Generation
                                        ~=
                                        CTX.MusicPlayGeneration
                                    then
                                        return
                                    end

                                    local Entry =
                                        Data.data
                                        and
                                        Data.data[1]

                                    if
                                        not Entry
                                        or
                                        not Entry.url
                                        or
                                        Entry.url == ""
                                    then

                                        error(
                                            "该歌曲暂未提供可播放音源",
                                            0
                                        )

                                    end

                                    ------------------------------------------------
                                    -- CACHE
                                    ------------------------------------------------

                                    local SongId =
                                        tostring(
                                            Result.id
                                        )

                                    local Asset =
                                        CTX.MusicAssetCache[
                                            SongId
                                        ]

                                    local FilePath

                                    if not Asset then

                                        CTX.SetMusicStatus(
                                            "状态：正在下载音乐..."
                                        )

                                        local Bytes =
                                            CTX.MusicHttp(
                                                Entry.url:
                                                    gsub(
                                                        "^http:",
                                                        "https:"
                                                    ),
                                                true
                                            )

                                        if
                                            Generation
                                            ~=
                                            CTX.MusicPlayGeneration
                                        then
                                            return
                                        end

                                        if
                                            type(Bytes)
                                            ~=
                                            "string"
                                            or
                                            #Bytes
                                            <
                                            1024
                                        then

                                            error(
                                                "音频下载失败",
                                                0
                                            )

                                        end

                                        local First,
                                            Second =
                                            Bytes:
                                                byte(
                                                    1,
                                                    2
                                                )

                                        local ValidMP3 =
                                            Bytes:
                                                sub(
                                                    1,
                                                    3
                                                )
                                            ==
                                            "ID3"
                                            or
                                            (
                                                First
                                                ==
                                                255
                                                and
                                                Second
                                                and
                                                Second
                                                >=
                                                224
                                            )

                                        if not ValidMP3 then

                                            error(
                                                "返回的不是有效 MP3 音频",
                                                0
                                            )

                                        end

                                        Asset,
                                            FilePath =
                                            CTX.SaveMusicBinary(
                                                "song-"
                                                ..
                                                SongId
                                                ..
                                                ".mp3",

                                                Bytes
                                            )

                                        CTX.MusicAssetCache[
                                            SongId
                                        ] =
                                            Asset
                                    end

                                    if
                                        Generation
                                        ~=
                                        CTX.MusicPlayGeneration
                                    then
                                        return
                                    end

                                    CTX.MusicState.CurrentFile =
                                        FilePath
                                        or
                                        (
                                            CTX.MUSIC_CACHE_FOLDER
                                            ..
                                            "/song-"
                                            ..
                                            SongId
                                            ..
                                            ".mp3"
                                        )

                                    ------------------------------------------------
                                    -- LOCAL PLAYBACK
                                    ------------------------------------------------

                                    CTX.MusicSound.SoundId =
                                        Asset

                                    CTX.SetMusicStatus(
                                        "状态：正在准备本地播放..."
                                    )

                                    local Waited =
                                        0

                                    while
                                        Generation
                                        ==
                                        CTX.MusicPlayGeneration
                                        and
                                        not CTX.MusicSound.IsLoaded
                                        and
                                        Waited
                                        <
                                        15
                                    do

                                        Waited +=
                                            task.wait(
                                                0.1
                                            )

                                    end

                                    if
                                        Generation
                                        ~=
                                        CTX.MusicPlayGeneration
                                    then
                                        return
                                    end

                                    if
                                        not CTX.MusicSound.IsLoaded
                                    then

                                        error(
                                            "本地 MP3 加载超时",
                                            0
                                        )

                                    end

                                    CTX.MusicState.Loading =
                                        false

                                    CTX.MusicState.Loaded =
                                        true

                                    CTX.MusicState.Ended =
                                        false

                                    CTX.MusicSound:
                                        Play()

                                    if
                                        not CTX.MusicState.WantsPlay
                                    then

                                        CTX.MusicSound:
                                            Pause()

                                    end

                                    CTX.MusicState.Playing =
                                        CTX.MusicSound.Playing

                                    CTX.MusicState.Paused =
                                        not
                                        CTX.MusicSound.Playing

                                    CTX.SetMusicStatus(
                                        CTX.MusicSound.Playing
                                        and
                                        "状态：网易云音乐 · 正在播放"
                                        or
                                        "状态：已暂停"
                                    )
                                end
                            )

                        if
                            not Success
                            and
                            Generation
                            ==
                            CTX.MusicPlayGeneration
                        then

                            CTX.MusicState.Loading =
                                false

                            CTX.MusicState.Loaded =
                                false

                            CTX.MusicState.WantsPlay =
                                false

                            CTX.MusicState.Playing =
                                false

                            CTX.SetMusicStatus(
                                "状态：播放失败"
                            )

                            CTX.Notify(
                                "音乐播放失败",
                                tostring(
                                    ErrorMessage
                                ),
                                "triangle-alert",
                                6
                            )

                        end

                    end
                )
            end

        --------------------------------------------------------
        -- 兼容旧代码调用
        --------------------------------------------------------

        CTX.PlayPipedResult =
            CTX.PlayNeteaseResult

        --------------------------------------------------------
        -- PLAY / PAUSE
        --------------------------------------------------------

        CTX.ToggleMusicPlayback =
            function()

                local Sound =
                    CTX.MusicSound

                if
                    CTX.MusicState.Loading
                then

                    CTX.MusicState.WantsPlay =
                        not
                        CTX.MusicState.WantsPlay

                    CTX.SetMusicStatus(
                        CTX.MusicState.WantsPlay
                        and
                        "状态：加载完成后播放"
                        or
                        "状态：加载完成后暂停"
                    )

                    return
                end

                if
                    not CTX.MusicState.Loaded
                    or
                    Sound.SoundId == ""
                then

                    CTX.Notify(
                        "音乐",
                        "请先搜索并播放一首歌曲",
                        "info",
                        3
                    )

                    return
                end

                if Sound.Playing then

                    Sound:
                        Pause()

                    CTX.MusicState.WantsPlay =
                        false

                    CTX.MusicState.Playing =
                        false

                    CTX.MusicState.Paused =
                        true

                    CTX.SetMusicStatus(
                        "状态：已暂停"
                    )

                else

                    if
                        Sound.TimeLength > 0
                        and
                        Sound.TimePosition
                        >=
                        Sound.TimeLength - 0.1
                    then

                        Sound.TimePosition =
                            0

                    end

                    Sound:
                        Resume()

                    CTX.MusicState.WantsPlay =
                        true

                    CTX.MusicState.Ended =
                        false

                    CTX.MusicState.Playing =
                        true

                    CTX.MusicState.Paused =
                        false

                    CTX.SetMusicStatus(
                        "状态：网易云音乐 · 正在播放"
                    )

                end
            end

        --------------------------------------------------------
        -- PREVIOUS / NEXT
        --------------------------------------------------------

        CTX.StepMusicQueue =
            function(Delta)

                local Queue =
                    CTX.MusicState.Queue

                if
                    type(Queue) ~= "table"
                    or
                    #Queue == 0
                then

                    CTX.Notify(
                        "播放列表为空",
                        "请先搜索歌曲",
                        "info",
                        3
                    )

                    return
                end

                local Current =
                    math.max(
                        1,
                        tonumber(
                            CTX.MusicState.QueueIndex
                        )
                        or
                        1
                    )

                local Index =
                    (
                        (
                            Current - 1 + Delta
                        )
                        %
                        #Queue
                    )
                    +
                    1

                CTX.PlayNeteaseResult(
                    Queue[Index],
                    Index
                )
            end

        --------------------------------------------------------
        -- STOP
        --------------------------------------------------------

        CTX.StopMusic =
    function()

        -- 停止播放以后清掉 Roblox 音乐 ID
        CTX.CurrentRobloxMusicId = nil

        CTX.MusicPlayGeneration += 1

                pcall(
                    function()

                        CTX.MusicSound:
                            Stop()

                    end
                )

                CTX.MusicState.Loading =
                    false

                CTX.MusicState.Playing =
                    false

                CTX.MusicState.Paused =
                    false

                CTX.MusicState.WantsPlay =
                    false

                CTX.MusicState.Ended =
                    false

                CTX.SetMusicStatus(
                    "状态：已停止"
                )
            end

        --------------------------------------------------------
        -- CACHE
        --------------------------------------------------------

        CTX.ClearAudioCacheFiles =
            function()

                CTX.StopMusic()

                CTX.MusicAssetCache = {}
                CTX.MusicCoverCache = {}

                if
                    type(listfiles) == "function"
                    and
                    type(delfile) == "function"
                then

                    local Success,
                        Files =
                        pcall(
                            listfiles,
                            CTX.MUSIC_CACHE_FOLDER
                        )

                    if
                        Success
                        and
                        type(Files) == "table"
                    then

                        for _,
                            File
                        in ipairs(
                            Files
                        ) do

                            pcall(
                                delfile,
                                File
                            )

                        end

                    end

                end

                CTX.SetMusicCoverAsset(
                    ""
                )

                CTX.Notify(
                    "音乐缓存",
                    "已清除本地歌曲和封面缓存",
                    "trash",
                    3
                )
            end

        CTX.ClearBadMusicCache =
            function()

                CTX.MusicAssetCache = {}
                CTX.MusicCoverCache = {}

                CTX.Notify(
                    "音乐缓存",
                    "已重置音乐资源缓存",
                    "refresh-cw",
                    2
                )
            end

        --------------------------------------------------------
        -- DEBUG
        --------------------------------------------------------

        CTX.PrintMusicDebug =
            function()

                print(
                    "\n========== CART3R MUSIC V12 / LUMA =========="
                )

                print(
                    "Backend : Netease / LUMA"
                )

                print(
                    "Title   : "
                    ..
                    tostring(
                        CTX.MusicState.CurrentTitle
                    )
                )

                print(
                    "Artist  : "
                    ..
                    tostring(
                        CTX.MusicState.CurrentUploader
                    )
                )

                print(
                    "Song ID : "
                    ..
                    tostring(
                        CTX.MusicState.CurrentVideoId
                    )
                )

                print(
                    "SoundId : "
                    ..
                    tostring(
                        CTX.MusicSound
                        and
                        CTX.MusicSound.SoundId
                    )
                )

                print(
                    "Loaded  : "
                    ..
                    tostring(
                        CTX.MusicSound
                        and
                        CTX.MusicSound.IsLoaded
                    )
                )

                print(
                    "Playing : "
                    ..
                    tostring(
                        CTX.MusicSound
                        and
                        CTX.MusicSound.Playing
                    )
                )

                print(
                    "=============================================\n"
                )
            end

        --------------------------------------------------------
        -- UI
        -- 保持你原来的 CART3R / OBSIDIAN 风格
        --------------------------------------------------------

        local MusicLeft =
    CTX.Tabs.Music:
        AddGroupbox({
            Side = "Left",
            Name = "音乐搜索",
            Description = "网易云音乐 · LUMA CORE",
            IconName = "search",
        })

local MusicRight =
    CTX.Tabs.Music:
        AddGroupbox({
            Side = "Right",
            Name = "播放器",
            Description = "NETEASE PLAYER",
            IconName = "music",
        })

        CTX.MusicLeft =
            MusicLeft

        CTX.MusicRight =
            MusicRight

        --------------------------------------------------------
        -- SEARCH INPUT
        --------------------------------------------------------

        MusicLeft:
            AddInput(
                "MusicSearchInput",

                {
                    Text = "搜索音乐",

                    Placeholder =
                        "歌名 / 歌手 / 网易云链接 / 歌曲ID",

                    Default = "",

                    Finished = false,
                }
            )

        MusicLeft:
            AddDivider(
                "搜索"
            )

        MusicLeft:
            AddButton(
                {
                    Text =
                        "搜索 / 打开歌曲",

                    Icon =
                        "search",

                    Func =
                        function()

                            local Input =
                                Library.Options.MusicSearchInput

                            local Query =
                                Input
                                and
                                tostring(
                                    Input.Value
                                    or
                                    ""
                                )
                                or
                                ""

                            Query =
                                Query:
                                    match(
                                        "^%s*(.-)%s*$"
                                    )

                            if Query == "" then

                                CTX.Notify(
                                    "音乐",
                                    "请输入歌名、歌手、网易云链接或歌曲ID",
                                    "triangle-alert",
                                    3
                                )

                                return
                            end

                            ------------------------------------------------
                            -- DIRECT ID / LINK
                            ------------------------------------------------

                            local ID =
                                Query:
                                    match(
                                        "^%d+$"
                                    )
                                or
                                Query:
                                    match(
                                        "[?&]id=(%d+)"
                                    )
                                or
                                Query:
                                    match(
                                        "/song/(%d+)"
                                    )

                            if ID then

                                local Direct = {

                                    id =
                                        ID,

                                    name =
                                        "网易云 / "
                                        ..
                                        ID,

                                    artist =
                                        "",

                                    duration =
                                        0,
                                }

                                CTX.MusicState.SearchResults =
                                    {
                                        Direct
                                    }

                                CTX.MusicState.SearchMap =
                                    {
                                        [
                                            "1. 网易云 / "
                                            ..
                                            ID
                                        ]
                                        =
                                        Direct
                                    }

                                CTX.MusicState.Queue =
                                    {
                                        Direct
                                    }

                                CTX.MusicState.QueueIndex =
                                    1

                                CTX.PlayNeteaseResult(
                                    Direct,
                                    1
                                )

                                return
                            end

                            ------------------------------------------------
                            -- SEARCH
                            ------------------------------------------------

------------------------------------------------
-- 清除上一次搜索结果
------------------------------------------------

CTX.MusicState.SearchResults =
    {}

CTX.MusicState.SearchMap =
    {}

CTX.MusicState.Queue =
    {}

CTX.MusicState.QueueIndex =
    0

local OldResultOption =
    Library.Options.MusicSearchResult

if OldResultOption then

    OldResultOption:
        SetValues({
            "正在搜索..."
        })

    OldResultOption:
        SetValue(
            "正在搜索..."
        )

end

                            CTX.MusicSearchGeneration +=
                                1

                            local SearchGeneration =
                                CTX.MusicSearchGeneration

                            CTX.SetMusicStatus(
                                "状态：正在搜索网易云..."
                            )

                            task.spawn(
                                function()

                                    local Success,
                                        Results =
                                        pcall(
                                            CTX.SearchNeteaseMusic,
                                            Query
                                        )

                                    if
                                        SearchGeneration
                                        ~=
                                        CTX.MusicSearchGeneration
                                    then
                                        return
                                    end

                                    if not Success then

                                        CTX.SetMusicStatus(
                                            "状态：搜索失败"
                                        )

                                        CTX.Notify(
                                            "网易云搜索失败",
                                            tostring(
                                                Results
                                            ),
                                            "triangle-alert",
                                            5
                                        )

                                        return
                                    end

                                    CTX.MusicState.SearchResults =
                                        Results

                                    CTX.MusicState.SearchMap =
                                        {}

                                    CTX.MusicState.Queue =
                                        Results

                                    CTX.MusicState.QueueIndex =
                                        0

                                    local Values =
                                        {}

                                    for Index,
                                        Result
                                    in ipairs(
                                        Results
                                    ) do

                                        local Display =
                                            tostring(
                                                Index
                                            )
                                            ..
                                            ". "
                                            ..
                                            tostring(
                                                Result.name
                                                or
                                                "未知歌曲"
                                            )

                                        if
                                            Result.artist
                                            and
                                            Result.artist
                                            ~=
                                            ""
                                        then

                                            Display =
                                                Display
                                                ..
                                                " • "
                                                ..
                                                tostring(
                                                    Result.artist
                                                )

                                        end

                                        if
                                            tonumber(
                                                Result.duration
                                            )
                                            and
                                            Result.duration
                                            >
                                            0
                                        then

                                            Display =
                                                Display
                                                ..
                                                " ["
                                                ..
                                                CTX.FormatMusicDuration(
                                                    Result.duration
                                                )
                                                ..
                                                "]"

                                        end

                                        Values[
                                            #Values + 1
                                        ] =
                                            Display

                                        CTX.MusicState.SearchMap[
                                            Display
                                        ] =
                                            Result
                                    end

                                    local ResultOption =
                                        Library.Options.MusicSearchResult

                                    if ResultOption then

                                        ResultOption:
                                            SetValues(
                                                #Values > 0
                                                and
                                                Values
                                                or
                                                {
                                                    "没有找到歌曲"
                                                }
                                            )

                                        if Values[1] then

                                            ResultOption:
                                                SetValue(
                                                    Values[1]
                                                )

                                        end

                                    end

                                    if #Results > 0 then

                                        CTX.SetMusicStatus(
                                            "状态：找到 "
                                            ..
                                            tostring(
                                                #Results
                                            )
                                            ..
                                            " 首歌曲"
                                        )

                                        CTX.Notify(
                                            "音乐搜索",
                                            "找到 "
                                            ..
                                            tostring(
                                                #Results
                                            )
                                            ..
                                            " 首网易云歌曲",
                                            "check",
                                            2
                                        )

                                    else

                                        CTX.SetMusicStatus(
                                            "状态：没有找到歌曲"
                                        )

                                    end
                                end
                            )
                        end,
                }
            )

        --------------------------------------------------------
        -- RESULTS
        --------------------------------------------------------

        MusicLeft:
            AddDropdown(
                "MusicSearchResult",

                {
                    Values = {
                        "请先搜索"
                    },

                    Default = 1,

                    Multi = false,

                    Searchable = true,

                    Text =
                        "搜索结果",
                }
            )

        MusicLeft:
            AddButton(
                {
                    Text =
                        "播放选中的歌曲",

                    Icon =
                        "play",

                    Func =
                        function()

                            local Option =
                                Library.Options.MusicSearchResult

                            local Selected =
                                Option
                                and
                                Option.Value

                            local Result =
                                Selected
                                and
                                CTX.MusicState.SearchMap[
                                    Selected
                                ]

                            if not Result then

                                CTX.Notify(
                                    "音乐",
                                    "请先搜索并选择歌曲",
                                    "info",
                                    3
                                )

                                return
                            end

                            local Index =
                                1

                            for i,
                                Song
                            in ipairs(
                                CTX.MusicState.Queue
                            ) do

                                if Song == Result then

                                    Index =
                                        i

                                    break

                                end
                            end

                            CTX.PlayNeteaseResult(
                                Result,
                                Index
                            )
                        end,
                }
            )

--------------------------------------------------------
        -- FAVORITES UI
        --------------------------------------------------------

        MusicLeft:
            AddDivider(
                "我的收藏"
            )

        MusicLeft:
            AddDropdown(
                "MusicFavoriteList",

                {
                    Values = {
                        "暂无收藏"
                    },

                    Default = 1,

                    Multi = false,

                    Searchable = true,

                    Text = "收藏歌曲",
                }
            )

        MusicLeft:
            AddButton(
                {
                    Text = "收藏当前歌曲",

                    Icon = "heart",

                    Func =
                        function()

                            CTX.AddCurrentMusicFavorite()

                        end,
                }
            )

        MusicLeft:
            AddButton(
                {
                    Text = "播放收藏歌曲",

                    Icon = "play",

                    Func =
                        function()

                            local Option =
                                Library.Options.MusicFavoriteList

                            local Selected =
                                Option
                                and
                                Option.Value

                            local Song =
                                Selected
                                and
                                CTX.MusicFavoriteMap[
                                    Selected
                                ]

                            if not Song then

                                CTX.Notify(
                                    "音乐收藏",
                                    "请选择一首收藏歌曲",
                                    "info",
                                    3
                                )

                                return
                            end

                            ------------------------------------------------
                            -- 把收藏歌临时作为播放队列
                            ------------------------------------------------

                            CTX.MusicState.Queue =
                                CTX.MusicFavorites

                            local Index = 1

                            for i, Item
                            in ipairs(
                                CTX.MusicFavorites
                            )
                            do

                                if Item == Song then
                                    Index = i
                                    break
                                end
                            end

                            CTX.PlayNeteaseResult(
                                Song,
                                Index
                            )
                        end,
                }
            )

        MusicLeft:
            AddButton(
                {
                    Text = "取消收藏",

                    Icon = "trash",

                    Func =
                        function()

                            CTX.RemoveSelectedMusicFavorite()

                        end,
                }
            )

        task.defer(
            function()

                CTX.RefreshMusicFavorites()

            end
        )

--------------------------------------------------------
-- ROBLOX MUSIC ID PLAYER
-- Roblox 音乐代码播放器 + 独立收藏
--------------------------------------------------------

CTX.ROBLOX_MUSIC_FAVORITES_FILE =
    "CART3R/roblox-music-favorites.json"

CTX.RobloxMusicFavorites =
    {}

CTX.RobloxMusicFavoriteMap =
    {}

CTX.CurrentRobloxMusicId =
    nil


--------------------------------------------------------
-- 保存 Roblox 音乐收藏
--------------------------------------------------------

CTX.SaveRobloxMusicFavorites =
    function()

        if type(writefile) ~= "function" then
            return
        end

        CTX.EnsureMusicFolder()

        local Success, Data =
            pcall(
                function()

                    return HttpService:JSONEncode(
                        CTX.RobloxMusicFavorites
                    )

                end
            )

        if Success then

            pcall(
                writefile,
                CTX.ROBLOX_MUSIC_FAVORITES_FILE,
                Data
            )

        end

    end


--------------------------------------------------------
-- 读取 Roblox 音乐收藏
--------------------------------------------------------

CTX.LoadRobloxMusicFavorites =
    function()

        CTX.RobloxMusicFavorites =
            {}

        if
            type(readfile) ~= "function"
            or
            type(isfile) ~= "function"
        then
            return
        end

        if
            not isfile(
                CTX.ROBLOX_MUSIC_FAVORITES_FILE
            )
        then
            return
        end

        local Success, Data =
            pcall(
                function()

                    return HttpService:JSONDecode(
                        readfile(
                            CTX.ROBLOX_MUSIC_FAVORITES_FILE
                        )
                    )

                end
            )

        if
            Success
            and
            type(Data) == "table"
        then

            CTX.RobloxMusicFavorites =
                Data

        end

    end


--------------------------------------------------------
-- 刷新 Roblox 收藏列表
--------------------------------------------------------

CTX.RefreshRobloxMusicFavorites =
    function()

        CTX.RobloxMusicFavoriteMap =
            {}

        local Values =
            {}

        for Index, Item
        in ipairs(
            CTX.RobloxMusicFavorites
        )
        do

            local ID =
                tostring(
                    Item.id
                    or
                    ""
                )

            local Name =
                tostring(
                    Item.name
                    or
                    (
                        "Roblox 音乐 "
                        ..
                        ID
                    )
                )

            local Display =
                tostring(Index)
                ..
                ". "
                ..
                Name
                ..
                " • "
                ..
                ID

            Values[
                #Values + 1
            ] =
                Display

            CTX.RobloxMusicFavoriteMap[
                Display
            ] =
                Item

        end

        local Option =
            Library.Options.RobloxMusicFavoriteList

        if Option then

            if #Values == 0 then

                Option:SetValues({
                    "暂无 Roblox 收藏"
                })

                Option:SetValue(
                    "暂无 Roblox 收藏"
                )

            else

                Option:SetValues(
                    Values
                )

                Option:SetValue(
                    Values[1]
                )

            end

        end

    end


--------------------------------------------------------
-- 清理 Roblox 音乐 ID
--------------------------------------------------------

CTX.ParseRobloxMusicId =
    function(Value)

        Value =
            tostring(
                Value
                or
                ""
            )

        Value =
            Value:match(
                "^%s*(.-)%s*$"
            )

        ------------------------------------------------
        -- 支持直接输入：
        -- 1843529605
        -- rbxassetid://1843529605
        -- https://www.roblox.com/library/1843529605/xxx
        ------------------------------------------------

        local ID =
            Value:match(
                "^%d+$"
            )
            or
            Value:match(
                "rbxassetid://(%d+)"
            )
            or
            Value:match(
                "/library/(%d+)"
            )
            or
            Value:match(
                "/asset/%?id=(%d+)"
            )
            or
            Value:match(
                "[?&]id=(%d+)"
            )

        return ID

    end


--------------------------------------------------------
-- 播放 Roblox 音乐 ID
--------------------------------------------------------

CTX.PlayRobloxMusicId =
    function(ID)

        ID =
            CTX.ParseRobloxMusicId(
                ID
            )

        if not ID then

            CTX.Notify(
                "Roblox 音乐",
                "请输入正确的 Roblox 音乐 ID",
                "triangle-alert",
                3
            )

            return

        end

        ------------------------------------------------
        -- 中断之前的网易云加载
        ------------------------------------------------

        CTX.MusicPlayGeneration +=
            1

        local Sound =
            CTX.MusicSound

        if not Sound then

            CTX.Notify(
                "Roblox 音乐",
                "音乐播放器没有创建成功",
                "triangle-alert",
                3
            )

            return

        end

        pcall(
            function()

                Sound:Stop()

            end
        )

        ------------------------------------------------
        -- 设置 Roblox 音频
        ------------------------------------------------

        Sound.SoundId =
            "rbxassetid://"
            ..
            tostring(ID)

        Sound.TimePosition =
            0

        Sound.Looped =
            CTX.MusicState.Looping
            ==
            true

        CTX.CurrentRobloxMusicId =
            tostring(ID)

        ------------------------------------------------
        -- 更新播放器状态
        ------------------------------------------------

        CTX.MusicState.Loading =
            true

        CTX.MusicState.Loaded =
            false

        CTX.MusicState.Playing =
            false

        CTX.MusicState.Paused =
            false

        CTX.MusicState.WantsPlay =
            true

        CTX.MusicState.Ended =
            false

        CTX.MusicState.CurrentTitle =
            "Roblox 音乐 "
            ..
            tostring(ID)

        CTX.MusicState.CurrentUploader =
            "Roblox Asset"

        CTX.MusicState.CurrentVideoId =
            nil

        CTX.MusicState.CurrentInstance =
            "Roblox Audio"

        CTX.SetMusicStatus(
            "状态：正在加载 Roblox 音乐..."
        )

        ------------------------------------------------
        -- 更新正在播放文字
        ------------------------------------------------

        if
            CTX.MusicNowPlayingLabel
            and
            CTX.MusicNowPlayingLabel.SetText
        then

            pcall(
                function()

                    CTX.MusicNowPlayingLabel:
                        SetText(
                            "Roblox 音乐\nID："
                            ..
                            tostring(ID)
                        )

                end
            )

        end

        ------------------------------------------------
        -- 播放
        ------------------------------------------------

        local Success, Error =
            pcall(
                function()

                    Sound:Play()

                end
            )

        if not Success then

            CTX.MusicState.Loading =
                false

            CTX.MusicState.Loaded =
                false

            CTX.SetMusicStatus(
                "状态：Roblox 音乐播放失败"
            )

            CTX.Notify(
                "Roblox 音乐",
                "播放失败："
                ..
                tostring(Error),
                "triangle-alert",
                4
            )

            return

        end

        ------------------------------------------------
        -- 等待音频加载
        ------------------------------------------------

        task.spawn(
            function()

                local Start =
                    tick()

                while
                    Sound
                    and
                    not Sound.IsLoaded
                    and
                    tick() - Start < 8
                do

                    task.wait(
                        0.1
                    )

                end

                if
                    CTX.CurrentRobloxMusicId
                    ~=
                    tostring(ID)
                then
                    return
                end

                CTX.MusicState.Loading =
                    false

                if Sound.IsLoaded then

                    CTX.MusicState.Loaded =
                        true

                    CTX.MusicState.Playing =
                        Sound.Playing

                    CTX.MusicState.Duration =
                        Sound.TimeLength

                    CTX.SetMusicStatus(
                        "状态：Roblox 音乐 · 正在播放"
                    )

                    CTX.Notify(
                        "Roblox 音乐",
                        "正在播放 ID："
                        ..
                        tostring(ID),
                        "play",
                        2
                    )

                else

                    CTX.MusicState.Loaded =
                        false

                    CTX.SetMusicStatus(
                        "状态：音频无法加载 / 没有权限"
                    )

                    CTX.Notify(
                        "Roblox 音乐",
                        "音频没有加载成功，可能是 ID 无效或当前游戏没有音频权限",
                        "triangle-alert",
                        4
                    )

                end

            end
        )

    end


--------------------------------------------------------
-- 收藏当前 Roblox 音乐
--------------------------------------------------------

CTX.AddCurrentRobloxMusicFavorite =
    function()

        local ID =
            CTX.CurrentRobloxMusicId

        if not ID then

            CTX.Notify(
                "Roblox 收藏",
                "请先播放一个 Roblox 音乐 ID",
                "info",
                3
            )

            return

        end

        ID =
            tostring(ID)

        ------------------------------------------------
        -- 防止重复
        ------------------------------------------------

        for _, Item
        in ipairs(
            CTX.RobloxMusicFavorites
        )
        do

            if
                tostring(
                    Item.id
                )
                ==
                ID
            then

                CTX.Notify(
                    "Roblox 收藏",
                    "这个音乐 ID 已经收藏过了",
                    "info",
                    3
                )

                return

            end

        end

        table.insert(
            CTX.RobloxMusicFavorites,

            {
                id =
                    ID,

                name =
                    "Roblox 音乐 "
                    ..
                    ID,
            }
        )

        CTX.SaveRobloxMusicFavorites()

        CTX.RefreshRobloxMusicFavorites()

        CTX.Notify(
            "Roblox 收藏",
            "已收藏 ID："
            ..
            ID,
            "heart",
            3
        )

    end


--------------------------------------------------------
-- 删除 Roblox 收藏
--------------------------------------------------------

CTX.RemoveSelectedRobloxMusicFavorite =
    function()

        local Option =
            Library.Options.RobloxMusicFavoriteList

        local Selected =
            Option
            and
            Option.Value

        local Target =
            Selected
            and
            CTX.RobloxMusicFavoriteMap[
                Selected
            ]

        if not Target then

            CTX.Notify(
                "Roblox 收藏",
                "请先选择一个收藏",
                "info",
                3
            )

            return

        end

        for Index, Item
        in ipairs(
            CTX.RobloxMusicFavorites
        )
        do

            if
                tostring(
                    Item.id
                )
                ==
                tostring(
                    Target.id
                )
            then

                table.remove(
                    CTX.RobloxMusicFavorites,
                    Index
                )

                break

            end

        end

        CTX.SaveRobloxMusicFavorites()

        CTX.RefreshRobloxMusicFavorites()

        CTX.Notify(
            "Roblox 收藏",
            "已取消收藏",
            "trash",
            2
        )

    end


--------------------------------------------------------
-- 读取 Roblox 收藏
--------------------------------------------------------

CTX.LoadRobloxMusicFavorites()


--------------------------------------------------------
-- ROBLOX 音乐 UI
--------------------------------------------------------

MusicLeft:
    AddDivider(
        "Roblox 音乐代码"
    )


MusicLeft:
    AddInput(
        "RobloxMusicIdInput",

        {
            Text =
                "Roblox 音乐 ID",

            Placeholder =
                "例如：1843529605",

            Default =
                "",

            Finished =
                false,
        }
    )


MusicLeft:
    AddButton(
        {
            Text =
                "播放 Roblox 音乐代码",

            Icon =
                "play",

            Func =
                function()

                    local Option =
                        Library.Options.RobloxMusicIdInput

                    local Value =
                        Option
                        and
                        Option.Value
                        or
                        ""

                    CTX.PlayRobloxMusicId(
                        Value
                    )

                end,
        }
    )


--------------------------------------------------------
-- ROBLOX 独立收藏
--------------------------------------------------------

MusicLeft:
    AddDivider(
        "Roblox 音乐收藏"
    )


MusicLeft:
    AddDropdown(
        "RobloxMusicFavoriteList",

        {
            Values = {
                "暂无 Roblox 收藏"
            },

            Default =
                1,

            Multi =
                false,

            Searchable =
                true,

            Text =
                "Roblox 收藏",
        }
    )


MusicLeft:
    AddButton(
        {
            Text =
                "收藏当前 Roblox 音乐",

            Icon =
                "heart",

            Func =
                function()

                    CTX.AddCurrentRobloxMusicFavorite()

                end,
        }
    )


MusicLeft:
    AddButton(
        {
            Text =
                "播放 Roblox 收藏",

            Icon =
                "play",

            Func =
                function()

                    local Option =
                        Library.Options.RobloxMusicFavoriteList

                    local Selected =
                        Option
                        and
                        Option.Value

                    local Item =
                        Selected
                        and
                        CTX.RobloxMusicFavoriteMap[
                            Selected
                        ]

                    if not Item then

                        CTX.Notify(
                            "Roblox 收藏",
                            "请选择一个 Roblox 音乐收藏",
                            "info",
                            3
                        )

                        return

                    end

                    CTX.PlayRobloxMusicId(
                        Item.id
                    )

                end,
        }
    )


MusicLeft:
    AddButton(
        {
            Text =
                "删除 Roblox 收藏",

            Icon =
                "trash",

            Func =
                function()

                    CTX.RemoveSelectedRobloxMusicFavorite()

                end,
        }
    )


task.defer(
    function()

        CTX.RefreshRobloxMusicFavorites()

    end
)

        MusicLeft:
            AddLabel(
                {
                    Text =
                        "音乐核心已完整替换为 LUMA 网易云方案。",

                    DoesWrap =
                        true,
                }
            )

        --------------------------------------------------------
        -- COVER
        --------------------------------------------------------

        MusicRight:
            AddDivider(
                "当前播放"
            )

        CTX.MusicCoverImage =
            MusicRight:
                AddImage(
                    "MusicCoverImage",

                    {
                        Image = CTX.CART3R_MINI_LOGO,

                        Height =
                            CTX.IsMobile
                            and
                            165
                            or
                            190,

                        BackgroundTransparency =
                            0.05,

                        ScaleType =
                            Enum.ScaleType.Crop,
                    }
                )

--------------------------------------------------------
        -- MUSIC VISUALIZER
        -- 封面下方音乐律动
        --------------------------------------------------------

        CTX.MusicVisualizerLabel =
            MusicRight:
                AddLabel(
                    {
                        Text =
                            "▁ ▁ ▁ ▁ ▁ ▁ ▁ ▁ ▁ ▁ ▁ ▁",

                        DoesWrap =
                            false,

                        Size =
                            18,
                    }
                )

        task.spawn(
            function()

                local Levels = {
                    "▁",
                    "▂",
                    "▃",
                    "▄",
                    "▅",
                    "▆",
                    "▇",
                    "█",
                }

                local Phase = 0

                while
                    not CTX.Unloaded
                    and
                    not Library.Unloaded
                do

                    local Sound =
                        CTX.MusicSound

                    local Bars = {}

                    if
                        Sound
                        and
                        Sound.Playing
                    then

                        Phase += 0.32

                        ------------------------------------------------
                        -- Roblox 当前声音强度
                        ------------------------------------------------

                        local Loudness =
                            tonumber(
                                Sound.PlaybackLoudness
                            )
                            or
                            0

                        local Strength =
                            math.clamp(
                                Loudness / 500,
                                0,
                                1
                            )

                        ------------------------------------------------
                        -- 12 根律动柱
                        ------------------------------------------------

                        for i = 1, 12 do

                            local Wave =
                                (
                                    math.sin(
                                        Phase
                                        +
                                        i * 0.72
                                    )
                                    +
                                    1
                                )
                                /
                                2

                            local Wave2 =
                                (
                                    math.sin(
                                        Phase * 1.55
                                        -
                                        i * 0.43
                                    )
                                    +
                                    1
                                )
                                /
                                2

                            local Value =
                                Strength * 0.72
                                +
                                Wave * 0.18
                                +
                                Wave2 * 0.10

                            ------------------------------------------------
                            -- 某些执行器 PlaybackLoudness 恒为 0
                            -- 播放时保留轻微动态
                            ------------------------------------------------

                            if Loudness <= 0 then

                                Value =
                                    0.12
                                    +
                                    Wave * 0.36
                                    +
                                    Wave2 * 0.16

                            end

                            local Level =
                                math.clamp(
                                    math.floor(
                                        Value
                                        *
                                        #Levels
                                    )
                                    +
                                    1,

                                    1,

                                    #Levels
                                )

                            Bars[i] =
                                Levels[Level]
                        end

                    else

                        for i = 1, 12 do
                            Bars[i] = "▁"
                        end
                    end

                    if
                        CTX.MusicVisualizerLabel
                        and
                        CTX.MusicVisualizerLabel.SetText
                    then

                        pcall(
                            function()

                                CTX.MusicVisualizerLabel:
                                    SetText(
                                        table.concat(
                                            Bars,
                                            " "
                                        )
                                    )
                            end
                        )
                    end

                    task.wait(
                        0.08
                    )
                end
            end
        )

        --------------------------------------------------------
        -- NOW PLAYING
        --------------------------------------------------------

        CTX.MusicNowPlayingLabel =
            MusicRight:
                AddLabel(
                    {
                        Text =
                            "暂无歌曲",

                        DoesWrap =
                            true,

                        Size =
                            15,
                    }
                )

        CTX.MusicStatusLabel =
            MusicRight:
                AddLabel(
                    {
                        Text =
                            "状态：等待播放",

                        DoesWrap =
                            true,
                    }
                )

        --------------------------------------------------------
        -- CONTROLS
        --------------------------------------------------------

        MusicRight:
            AddDivider(
                "播放控制"
            )

        MusicRight:
            AddButton(
                {
                    Text =
                        "上一首",

                    Icon =
                        "skip-back",

                    Func =
                        function()

                            CTX.StepMusicQueue(
                                -1
                            )

                        end,
                }
            )

        MusicRight:
            AddButton(
                {
                    Text =
                        "播放 / 暂停",

                    Icon =
                        "play",

                    Func =
                        function()

                            CTX.ToggleMusicPlayback()

                        end,
                }
            )

        MusicRight:
            AddButton(
                {
                    Text =
                        "下一首",

                    Icon =
                        "skip-forward",

                    Func =
                        function()

                            CTX.StepMusicQueue(
                                1
                            )

                        end,
                }
            )

        MusicRight:
            AddButton(
                {
                    Text =
                        "停止",

                    Icon =
                        "square",

                    Func =
                        function()

                            CTX.StopMusic()

                        end,
                }
            )

        --------------------------------------------------------
        -- LOOP
        --------------------------------------------------------

        MusicRight:
            AddToggle(
                "MusicLoop",

                {
                    Text =
                        "单曲循环",

                    Default =
                        false,

                    Callback =
                        function(Value)

                            CTX.MusicState.Looping =
                                Value
                                ==
                                true

                            if CTX.MusicSound then

                                CTX.MusicSound.Looped =
                                    Value
                                    ==
                                    true

                            end
                        end,
                }
            )

        --------------------------------------------------------
        -- VOLUME
        --------------------------------------------------------

        MusicRight:
            AddSlider(
                "MusicVolume",

                {
                    Text =
                        "音量",

                    Default =
                        70,

                    Min =
                        0,

                    Max =
                        100,

                    Rounding =
                        0,

                    Suffix =
                        "%",

                    Callback =
                        function(Value)

                            if CTX.MusicSound then

                                CTX.MusicSound.Volume =
                                    math.clamp(
                                        tonumber(Value)
                                        or
                                        70,

                                        0,

                                        100
                                    )
                                    /
                                    100

                            end
                        end,
                }
            )

        --------------------------------------------------------
        -- PROGRESS
        --------------------------------------------------------

        CTX.MusicProgressLabel =
            MusicRight:
                AddLabel(
                    "00:00 / 00:00"
                )

        MusicRight:
            AddSlider(
                "MusicSeek",

                {
                    Text =
                        "播放进度",

                    Default =
                        0,

                    Min =
                        0,

                    Max =
                        100,

                    Rounding =
                        0,

                    Suffix =
                        "%",

                    Callback =
                        function(Value)

                            if
                                CTX.MusicSeekUpdating
                            then
                                return
                            end

                            local Sound =
                                CTX.MusicSound

                            if
                                Sound
                                and
                                CTX.MusicState.Loaded
                                and
                                Sound.TimeLength
                                >
                                0
                            then

                                Sound.TimePosition =
                                    math.clamp(
                                        tonumber(Value)
                                        or
                                        0,

                                        0,

                                        100
                                    )
                                    /
                                    100
                                    *
                                    math.max(
                                        0,
                                        Sound.TimeLength
                                        -
                                        0.05
                                    )

                            end
                        end,
                }
            )

        --------------------------------------------------------
        -- CACHE
        --------------------------------------------------------

        MusicRight:
            AddDivider(
                "维护"
            )

        MusicRight:
            AddButton(
                {
                    Text =
                        "清除音乐缓存",

                    Icon =
                        "trash",

                    Func =
                        function()

                            CTX.ClearAudioCacheFiles()

                        end,
                }
            )

        MusicRight:
            AddButton(
                {
                    Text =
                        "打印音乐调试",

                    Icon =
                        "terminal",

                    Func =
                        function()

                            CTX.PrintMusicDebug()

                        end,
                }
            )

        --------------------------------------------------------
        -- ENDED
        --------------------------------------------------------

        CTX.MusicEndedConnection =
            CTX.MusicSound.Ended:
                Connect(
                    function()

                        if
                            CTX.MusicState.Looping
                        then

                            CTX.MusicSound.TimePosition =
                                0

                            CTX.MusicSound:
                                Play()

                            CTX.MusicState.WantsPlay =
                                true

                            CTX.MusicState.Ended =
                                false

                            CTX.SetMusicStatus(
                                "状态：网易云音乐 · 单曲循环"
                            )

                        elseif
                            type(
                                CTX.MusicState.Queue
                            )
                            ==
                            "table"
                            and
                            #CTX.MusicState.Queue
                            >
                            1
                        then

                            CTX.StepMusicQueue(
                                1
                            )

                        else

                            CTX.MusicState.Playing =
                                false

                            CTX.MusicState.Paused =
                                false

                            CTX.MusicState.WantsPlay =
                                false

                            CTX.MusicState.Ended =
                                true

                            CTX.SetMusicStatus(
                                "状态：播放结束"
                            )

                        end
                    end
                )

        --------------------------------------------------------
        -- PROGRESS LOOP
        --------------------------------------------------------

        task.spawn(
            function()

                while
                    not CTX.Unloaded
                    and
                    not Library.Unloaded
                do

                    pcall(
                        function()

                            local Sound =
                                CTX.MusicSound

                            if not Sound then
                                return
                            end

                            local Position =
                                tonumber(
                                    Sound.TimePosition
                                )
                                or
                                0

                            local Duration =
                                (
                                    Sound.TimeLength
                                    >
                                    0
                                    and
                                    Sound.TimeLength
                                )
                                or
                                (
                                    CTX.MusicState.Duration
                                    or
                                    0
                                )

                            if
                                CTX.MusicProgressLabel
                                and
                                CTX.MusicProgressLabel.SetText
                            then

                                CTX.MusicProgressLabel:
                                    SetText(
                                        CTX.FormatMusicDuration(
                                            Position
                                        )
                                        ..
                                        " / "
                                        ..
                                        CTX.FormatMusicDuration(
                                            Duration
                                        )
                                    )

                            end

                            local SeekOption =
                                Library.Options.MusicSeek

                            if
                                SeekOption
                                and
                                SeekOption.SetValue
                            then

                                local Ratio =
                                    Duration
                                    >
                                    0
                                    and
                                    math.clamp(
                                        Position
                                        /
                                        Duration,

                                        0,

                                        1
                                    )
                                    or
                                    0

                                CTX.MusicSeekUpdating =
                                    true

                                SeekOption:
                                    SetValue(
                                        math.floor(
                                            Ratio
                                            *
                                            100
                                            +
                                            0.5
                                        )
                                    )

                                CTX.MusicSeekUpdating =
                                    false

                            end

                            CTX.MusicState.Playing =
                                Sound.Playing

                            CTX.MusicState.Paused =
                                CTX.MusicState.Loaded
                                and
                                not Sound.Playing
                                and
                                not
                                CTX.MusicState.Ended
                        end
                    )

                    task.wait(
                        0.5
                    )
                end
            end
        )

--============================================================
        -- CART3R IMMERSIVE 3D LYRICS
        -- NETEASE YRC / LRC
        --============================================================

        --------------------------------------------------------
        -- CONFIG / STATE
        --------------------------------------------------------

        CTX.Music3DLyrics = {
            Enabled = true,

            Mode = "沉浸散布",

            Distance = 10,
            Scale = 100,

            ShowTranslation = true,
            Karaoke = true,

            Lyrics = {},
            Translation = {},

            CurrentIndex = 0,
            CurrentSongId = nil,

            Generation = 0,

            FixedCFrame = nil,
            ScatterX = 0,
            ScatterY = 0,
            ScatterZ = 0,

            LastLineChange = 0,

            Loaded = false,
            Source = "NONE",
        }

        CTX.MusicLyricsCache =
            CTX.MusicLyricsCache
            or
            {}

        --------------------------------------------------------
        -- TEXT ESCAPE
        -- RichText 防止歌词里的 <> & 破坏标签
        --------------------------------------------------------

        CTX.EscapeLyricRichText =
            function(Text)

                Text =
                    tostring(
                        Text
                        or
                        ""
                    )

                Text =
                    Text:gsub(
                        "&",
                        "&amp;"
                    )

                Text =
                    Text:gsub(
                        "<",
                        "&lt;"
                    )

                Text =
                    Text:gsub(
                        ">",
                        "&gt;"
                    )

                return Text
            end

        --------------------------------------------------------
        -- LRC PARSER
        --------------------------------------------------------

        CTX.ParseLRC =
            function(Content)

                local Lyrics = {}

                Content =
                    tostring(
                        Content
                        or
                        ""
                    )

                Content =
                    Content:gsub(
                        "\r\n",
                        "\n"
                    )

                Content =
                    Content:gsub(
                        "\r",
                        "\n"
                    )

                for RawLine
                in
                    (
                        Content
                        ..
                        "\n"
                    ):
                    gmatch(
                        "(.-)\n"
                    )
                do

                    local Text =
                        RawLine:gsub(
                            "%b[]",
                            ""
                        )

                    Text =
                        Text:
                            match(
                                "^%s*(.-)%s*$"
                            )
                        or
                        ""

                    ------------------------------------------------
                    -- mm:ss.xxx
                    ------------------------------------------------

                    local FoundTimestamp =
                        false

                    for
                        Minutes,
                        Seconds,
                        Fraction
                    in
                        RawLine:gmatch(
                            "%[(%d+):(%d+)[%.:](%d+)%]"
                        )
                    do

                        FoundTimestamp =
                            true

                        local FractionNumber =
                            tonumber(
                                Fraction
                            )
                            or
                            0

                        if #Fraction == 1 then

                            FractionNumber =
                                FractionNumber
                                /
                                10

                        elseif #Fraction == 2 then

                            FractionNumber =
                                FractionNumber
                                /
                                100

                        else

                            FractionNumber =
                                FractionNumber
                                /
                                (
                                    10
                                    ^
                                    #Fraction
                                )
                        end

                        local Time =
                            (
                                tonumber(
                                    Minutes
                                )
                                or
                                0
                            )
                            *
                            60
                            +
                            (
                                tonumber(
                                    Seconds
                                )
                                or
                                0
                            )
                            +
                            FractionNumber

                        if Text ~= "" then

                            Lyrics[
                                #Lyrics + 1
                            ] =
                                {
                                    start = Time,
                                    text = Text,
                                    words = nil,
                                }
                        end
                    end

                    ------------------------------------------------
                    -- mm:ss
                    ------------------------------------------------

                    if
                        not FoundTimestamp
                    then

                        for
                            Minutes,
                            Seconds
                        in
                            RawLine:gmatch(
                                "%[(%d+):(%d+)%]"
                            )
                        do

                            local Time =
                                (
                                    tonumber(
                                        Minutes
                                    )
                                    or
                                    0
                                )
                                *
                                60
                                +
                                (
                                    tonumber(
                                        Seconds
                                    )
                                    or
                                    0
                                )

                            if Text ~= "" then

                                Lyrics[
                                    #Lyrics + 1
                                ] =
                                    {
                                        start = Time,
                                        text = Text,
                                        words = nil,
                                    }
                            end
                        end
                    end
                end

                table.sort(
                    Lyrics,

                    function(A, B)

                        return
                            A.start
                            <
                            B.start

                    end
                )

                for Index,
                    Line
                in ipairs(
                    Lyrics
                )
                do

                    local Next =
                        Lyrics[
                            Index + 1
                        ]

                    Line.finish =
                        Next
                        and
                        Next.start
                        or
                        (
                            Line.start
                            +
                            8
                        )

                    Line.duration =
                        math.max(
                            0.2,
                            Line.finish
                            -
                            Line.start
                        )
                end

                return Lyrics
            end

        --------------------------------------------------------
        -- YRC PARSER
        -- 网易云逐字歌词
        --------------------------------------------------------

        CTX.ParseYRC =
            function(Content)

                local Lyrics = {}

                Content =
                    tostring(
                        Content
                        or
                        ""
                    )

                Content =
                    Content:gsub(
                        "\r\n",
                        "\n"
                    )

                Content =
                    Content:gsub(
                        "\r",
                        "\n"
                    )

                for RawLine
                in
                    (
                        Content
                        ..
                        "\n"
                    ):
                    gmatch(
                        "(.-)\n"
                    )
                do

                    ------------------------------------------------
                    -- 跳过 JSON 元信息
                    ------------------------------------------------

                    if
                        RawLine:sub(
                            1,
                            1
                        )
                        ~=
                        "{"
                    then

                        local
                            LineStart,
                            LineDuration,
                            Body =
                            RawLine:
                                match(
                                    "^%[(%d+),(%d+)%](.+)$"
                                )

                        if
                            LineStart
                            and
                            LineDuration
                            and
                            Body
                        then

                            local Words = {}
                            local FullText = ""

                            for
                                WordStart,
                                WordDuration,
                                WordText
                            in
                                Body:gmatch(
                                    "%((%d+),(%d+),[^%)]*%)([^%(]*)"
                                )
                            do

                                WordText =
                                    tostring(
                                        WordText
                                        or
                                        ""
                                    )

                                if
                                    WordText
                                    ~=
                                    ""
                                then

                                    FullText =
                                        FullText
                                        ..
                                        WordText

                                    Words[
                                        #Words + 1
                                    ] =
                                        {
                                            start =
                                                (
                                                    tonumber(
                                                        WordStart
                                                    )
                                                    or
                                                    0
                                                )
                                                /
                                                1000,

                                            duration =
                                                math.max(
                                                    0.01,

                                                    (
                                                        tonumber(
                                                            WordDuration
                                                        )
                                                        or
                                                        0
                                                    )
                                                    /
                                                    1000
                                                ),

                                            text =
                                                WordText,
                                        }
                                end
                            end

                            if
                                FullText
                                ~=
                                ""
                            then

                                local Start =
                                    (
                                        tonumber(
                                            LineStart
                                        )
                                        or
                                        0
                                    )
                                    /
                                    1000

                                local Duration =
                                    (
                                        tonumber(
                                            LineDuration
                                        )
                                        or
                                        0
                                    )
                                    /
                                    1000

                                Lyrics[
                                    #Lyrics + 1
                                ] =
                                    {
                                        start = Start,

                                        finish =
                                            Start
                                            +
                                            math.max(
                                                Duration,
                                                0.2
                                            ),

                                        duration =
                                            math.max(
                                                Duration,
                                                0.2
                                            ),

                                        text =
                                            FullText,

                                        words =
                                            Words,
                                    }
                            end
                        end
                    end
                end

                table.sort(
                    Lyrics,

                    function(A, B)

                        return
                            A.start
                            <
                            B.start

                    end
                )

                return Lyrics
            end

        --------------------------------------------------------
        -- TRANSLATION MATCH
        --------------------------------------------------------

        CTX.AttachLyricTranslation =
            function(
                Lyrics,
                Translation
            )

                if
                    type(Lyrics)
                    ~=
                    "table"
                    or
                    type(Translation)
                    ~=
                    "table"
                then
                    return
                end

                for _,
                    Line
                in ipairs(
                    Lyrics
                )
                do

                    local BestText = nil
                    local BestDistance = 999

                    for _,
                        Trans
                    in ipairs(
                        Translation
                    )
                    do

                        local Distance =
                            math.abs(
                                (
                                    Trans.start
                                    or
                                    0
                                )
                                -
                                (
                                    Line.start
                                    or
                                    0
                                )
                            )

                        if
                            Distance
                            <
                            BestDistance
                        then

                            BestDistance =
                                Distance

                            BestText =
                                Trans.text
                        end

                        if
                            Trans.start
                            >
                            Line.start
                            +
                            0.5
                        then

                            break
                        end
                    end

                    if
                        BestDistance
                        <=
                        0.45
                    then

                        Line.translation =
                            BestText
                    end
                end
            end

        --------------------------------------------------------
        -- FETCH NETEASE LYRICS
        --------------------------------------------------------

        CTX.FetchNeteaseLyrics =
            function(SongId)

                SongId =
                    tostring(
                        SongId
                        or
                        ""
                    )

                if SongId == "" then
                    return nil
                end

                if
                    CTX.MusicLyricsCache[
                        SongId
                    ]
                then

                    return
                        CTX.MusicLyricsCache[
                            SongId
                        ]
                end

                local Data

                ------------------------------------------------
                -- 新版歌词接口：优先 YRC
                ------------------------------------------------

                local Success,
                    Result =
                    pcall(
                        CTX.MusicJson,

                        "/api/song/lyric/v1?id="
                        ..
                        SongId
                        ..
                        "&cp=false"
                        ..
                        "&tv=0"
                        ..
                        "&lv=0"
                        ..
                        "&rv=0"
                        ..
                        "&kv=0"
                        ..
                        "&yv=0"
                        ..
                        "&ytv=0"
                        ..
                        "&yrv=0"
                    )

                if Success then
                    Data = Result
                end

                ------------------------------------------------
                -- 老接口兜底
                ------------------------------------------------

                if
                    type(Data)
                    ~=
                    "table"
                then

                    local OldSuccess,
                        OldResult =
                        pcall(
                            CTX.MusicJson,

                            "/api/song/lyric?id="
                            ..
                            SongId
                            ..
                            "&lv=-1"
                            ..
                            "&kv=-1"
                            ..
                            "&tv=-1"
                        )

                    if OldSuccess then
                        Data = OldResult
                    end
                end

                if
                    type(Data)
                    ~=
                    "table"
                then

                    error(
                        "无法获取网易云歌词",
                        0
                    )
                end

                ------------------------------------------------
                -- YRC
                ------------------------------------------------

                local Lyrics = {}
                local Source =
                    "LRC"

                local YRC =
                    Data.yrc
                    and
                    Data.yrc.lyric

                if
                    type(YRC)
                    ==
                    "string"
                    and
                    YRC
                    ~=
                    ""
                then

                    local Parsed =
                        CTX.ParseYRC(
                            YRC
                        )

                    if
                        #Parsed
                        >
                        0
                    then

                        Lyrics =
                            Parsed

                        Source =
                            "YRC"
                    end
                end

                ------------------------------------------------
                -- 普通 LRC
                ------------------------------------------------

                if
                    #Lyrics
                    ==
                    0
                then

                    local LRC =
                        Data.lrc
                        and
                        Data.lrc.lyric

                    if
                        type(LRC)
                        ==
                        "string"
                    then

                        Lyrics =
                            CTX.ParseLRC(
                                LRC
                            )
                    end
                end

                ------------------------------------------------
                -- 翻译歌词
                ------------------------------------------------

                local Translation = {}

                local TranslationText =
                    (
                        Data.tlyric
                        and
                        Data.tlyric.lyric
                    )
                    or
                    (
                        Data.ytlrc
                        and
                        Data.ytlrc.lyric
                    )

                if
                    type(
                        TranslationText
                    )
                    ==
                    "string"
                    and
                    TranslationText
                    ~=
                    ""
                then

                    Translation =
                        CTX.ParseLRC(
                            TranslationText
                        )

                    CTX.AttachLyricTranslation(
                        Lyrics,
                        Translation
                    )
                end

                local ResultData = {
                    lyrics = Lyrics,
                    source = Source,
                }

                CTX.MusicLyricsCache[
                    SongId
                ] =
                    ResultData

                return ResultData
            end

        --------------------------------------------------------
        -- 3D OBJECT
        --------------------------------------------------------

        CTX.Create3DLyricObject =
            function()

                if
                    CTX.MusicLyricAnchor
                    and
                    CTX.MusicLyricAnchor.Parent
                then

                    return
                end

                ------------------------------------------------
                -- Invisible anchor
                ------------------------------------------------

                local Anchor =
                    Instance.new(
                        "Part"
                    )

                Anchor.Name =
                    "CART3R_3D_LYRIC_ANCHOR"

                Anchor.Size =
                    Vector3.new(
                        8,
                        3,
                        0.05
                    )

                Anchor.Transparency =
                    1

                Anchor.Anchored =
                    true

                Anchor.CanCollide =
                    false

                Anchor.CanTouch =
                    false

                Anchor.CanQuery =
                    false

                Anchor.CastShadow =
                    false

                Anchor.CFrame =
                    CFrame.new(
                        0,
                        -500,
                        0
                    )

                Anchor.Parent =
                    workspace

                CTX.MusicLyricAnchor =
                    Anchor

                ------------------------------------------------
                -- REAL WORLD SURFACE GUI
                -- 不再自动朝向相机
                ------------------------------------------------

                ------------------------------------------------
                -- WORLD SPACE SURFACE GUI
                ------------------------------------------------

                local Billboard =
                    Instance.new(
                        "SurfaceGui"
                    )

                Billboard.Name =
                    "CART3R_IMMERSIVE_LYRICS"

                Billboard.Adornee =
                    Anchor

                Billboard.Face =
                    Enum.NormalId.Front

                Billboard.AlwaysOnTop =
                    false

                Billboard.LightInfluence =
                    0

                ------------------------------------------------
                -- 用 FixedSize，避免 PixelsPerStud 兼容问题
                ------------------------------------------------

                Billboard.SizingMode =
                    Enum.SurfaceGuiSizingMode.FixedSize

                Billboard.CanvasSize =
                    Vector2.new(
                        900,
                        320
                    )

                Billboard.Enabled =
                    false

                Billboard.Parent =
                    Anchor

                CTX.MusicLyricBillboard =
                    Billboard

                ------------------------------------------------
                -- Root
                ------------------------------------------------

                local Root =
                    Instance.new(
                        "Frame"
                    )

                Root.Name =
                    "Root"

                Root.BackgroundTransparency =
                    1

                Root.Size =
                    UDim2.fromScale(
                        1,
                        1
                    )

                Root.Parent =
                    Billboard

                CTX.MusicLyricRoot =
                    Root

                ------------------------------------------------
                -- UIScale animation
                ------------------------------------------------

                local Scale =
                    Instance.new(
                        "UIScale"
                    )

                Scale.Scale =
                    1

                Scale.Parent =
                    Root

                CTX.MusicLyricUIScale =
                    Scale

                ------------------------------------------------
                -- Accent
                ------------------------------------------------

                local Accent =
                    Instance.new(
                        "Frame"
                    )

                Accent.Name =
                    "Accent"

                Accent.AnchorPoint =
                    Vector2.new(
                        0.5,
                        0.5
                    )

                Accent.Position =
                    UDim2.fromScale(
                        0.5,
                        0.18
                    )

                Accent.Size =
                    UDim2.fromScale(
                        0.13,
                        0.018
                    )

                Accent.BackgroundColor3 =
                    Color3.fromRGB(
                        185,
                        18,
                        38
                    )

                Accent.BorderSizePixel =
                    0

                Accent.Parent =
                    Root

                local AccentCorner =
                    Instance.new(
                        "UICorner"
                    )

                AccentCorner.CornerRadius =
                    UDim.new(
                        1,
                        0
                    )

                AccentCorner.Parent =
                    Accent

                CTX.MusicLyricAccent =
                    Accent

------------------------------------------------
                -- CART3R FAR GLOW
                -- 远层红色柔光
                ------------------------------------------------

                local FarGlow =
                    Instance.new("TextLabel")

                FarGlow.Name =
                    "CART3R_LyricGlowFar"

                FarGlow.BackgroundTransparency =
                    1

                FarGlow.AnchorPoint =
                    Vector2.new(
                        0.5,
                        0.5
                    )

                FarGlow.Position =
                    UDim2.fromScale(
                        0.5,
                        0.47
                    )

                FarGlow.Size =
                    UDim2.fromScale(
                        1.04,
                        0.47
                    )

                FarGlow.Font =
                    Enum.Font.GothamBold

                FarGlow.Text =
                    ""

                FarGlow.TextColor3 =
                    Color3.fromRGB(
                        255,
                        0,
                        35
                    )

                FarGlow.TextStrokeColor3 =
                    Color3.fromRGB(
                        255,
                        0,
                        35
                    )

                FarGlow.TextStrokeTransparency =
                    0.38

                FarGlow.TextTransparency =
                    0.42

                FarGlow.TextScaled =
                    true

                FarGlow.RichText =
                    false

                FarGlow.ZIndex =
                    1

                FarGlow.Parent =
                    Root

                local FarScale =
                    Instance.new("UIScale")

                FarScale.Scale =
                    1.18

                FarScale.Parent =
                    FarGlow

                CTX.MusicLyricGlowFar =
                    FarGlow

                CTX.MusicLyricGlowFarScale =
                    FarScale

                ------------------------------------------------
                -- CART3R NEAR GLOW
                -- 近层强红辉光
                ------------------------------------------------

                local NearGlow =
                    Instance.new("TextLabel")

                NearGlow.Name =
                    "CART3R_LyricGlowNear"

                NearGlow.BackgroundTransparency =
                    1

                NearGlow.AnchorPoint =
                    Vector2.new(
                        0.5,
                        0.5
                    )

                NearGlow.Position =
                    UDim2.fromScale(
                        0.5,
                        0.46
                    )

                NearGlow.Size =
                    UDim2.fromScale(
                        1,
                        0.43
                    )

                NearGlow.Font =
                    Enum.Font.GothamBold

                NearGlow.Text =
                    ""

                NearGlow.TextColor3 =
                    Color3.fromRGB(
                        255,
                        20,
                        55
                    )

                NearGlow.TextStrokeColor3 =
                    Color3.fromRGB(
                        255,
                        15,
                        45
                    )

                NearGlow.TextStrokeTransparency =
    0.05

NearGlow.TextTransparency =
    0.20

                NearGlow.TextScaled =
                    true

                NearGlow.RichText =
                    false

                NearGlow.ZIndex =
                    2

                NearGlow.Parent =
                    Root

                local NearScale =
                    Instance.new("UIScale")

                NearScale.Scale =
                    1.10

                NearScale.Parent =
                    NearGlow

                CTX.MusicLyricGlowNear =
                    NearGlow

                CTX.MusicLyricGlowNearScale =
                    NearScale

                ------------------------------------------------
                -- 保留旧变量兼容
                ------------------------------------------------

                CTX.MusicLyricGlow =
                    NearGlow

                ------------------------------------------------
                -- Current lyric
                ------------------------------------------------

                local Current =
                    Instance.new(
                        "TextLabel"
                    )

                Current.Name =
                    "Current"

                Current.BackgroundTransparency =
                    1

                Current.AnchorPoint =
                    Vector2.new(
                        0.5,
                        0.5
                    )

                Current.Position =
                    UDim2.fromScale(
                        0.5,
                        0.45
                    )

                Current.Size =
                    UDim2.fromScale(
                        0.96,
                        0.38
                    )

                Current.Font =
                    Enum.Font.GothamBold

                Current.Text =
                    ""

                Current.TextColor3 =
                    Color3.fromRGB(
                        245,
                        245,
                        248
                    )

                Current.TextStrokeColor3 =
                    Color3.fromRGB(
                        12,
                        12,
                        16
                    )

                Current.TextStrokeTransparency =
                    0.20

                Current.TextScaled =
                    true

                Current.RichText =
                    true

                Current.ZIndex =
                    3

                Current.Parent =
                    Root

------------------------------------------------
                -- REAL CART3R TEXT GLOW
                -- 和主 UI 一样使用 UIShadow
                ------------------------------------------------

                local LyricShadowOK =
                    pcall(
                        function()

                            ------------------------------------------------
                            -- FAR SHADOW
                            ------------------------------------------------

                            local RealLyricGlowFar =
                                Instance.new(
                                    "UIShadow"
                                )

                            RealLyricGlowFar.Name =
                                "CART3R_RealLyricGlowFar"

                            RealLyricGlowFar.Mode =
                                Enum.ApplyShadowMode.Text

                            RealLyricGlowFar.Color =
                                Color3.fromRGB(
                                    255,
                                    0,
                                    35
                                )

                            RealLyricGlowFar.BlurRadius =
                                UDim.new(
                                    0,
                                    32
                                )

                            RealLyricGlowFar.Offset =
                                UDim2.fromOffset(
                                    0,
                                    0
                                )

                            RealLyricGlowFar.Transparency =
                                0.58

                            RealLyricGlowFar.ZIndex =
                                -2

                            RealLyricGlowFar.Parent =
                                Current

                            CTX.MusicLyricRealGlowFar =
                                RealLyricGlowFar


                            ------------------------------------------------
                            -- NEAR SHADOW
                            ------------------------------------------------

                            local RealLyricGlowNear =
                                Instance.new(
                                    "UIShadow"
                                )

                            RealLyricGlowNear.Name =
                                "CART3R_RealLyricGlowNear"

                            RealLyricGlowNear.Mode =
                                Enum.ApplyShadowMode.Text

                            RealLyricGlowNear.Color =
                                Color3.fromRGB(
                                    255,
                                    20,
                                    55
                                )

                            RealLyricGlowNear.BlurRadius =
                                UDim.new(
                                    0,
                                    15
                                )

                            RealLyricGlowNear.Offset =
                                UDim2.fromOffset(
                                    0,
                                    0
                                )

                            RealLyricGlowNear.Transparency =
                                0.30

                            RealLyricGlowNear.ZIndex =
                                -1

                            RealLyricGlowNear.Parent =
                                Current

                            CTX.MusicLyricRealGlowNear =
                                RealLyricGlowNear
                        end
                    )

                if not LyricShadowOK then

                    warn(
                        "[CART3R] UIShadow lyrics glow unavailable"
                    )

                end

                CTX.MusicLyricCurrent =
                    Current

                ------------------------------------------------
                -- Translation
                ------------------------------------------------

                local Translation =
                    Instance.new(
                        "TextLabel"
                    )

                Translation.Name =
                    "Translation"

                Translation.BackgroundTransparency =
                    1

                Translation.AnchorPoint =
                    Vector2.new(
                        0.5,
                        0.5
                    )

                Translation.Position =
                    UDim2.fromScale(
                        0.5,
                        0.69
                    )

                Translation.Size =
                    UDim2.fromScale(
                        0.82,
                        0.15
                    )

                Translation.Font =
                    Enum.Font.GothamMedium

                Translation.Text =
                    ""

                Translation.TextColor3 =
                    Color3.fromRGB(
                        205,
                        205,
                        212
                    )

                Translation.TextStrokeColor3 =
                    Color3.fromRGB(
                        10,
                        10,
                        12
                    )

                Translation.TextStrokeTransparency =
                    0.38

                Translation.TextScaled =
                    true

                Translation.ZIndex =
                    3

                Translation.Parent =
                    Root

                CTX.MusicLyricTranslation =
                    Translation

                ------------------------------------------------
                -- Next lyric
                ------------------------------------------------

                local Next =
                    Instance.new(
                        "TextLabel"
                    )

                Next.Name =
                    "Next"

                Next.BackgroundTransparency =
                    1

                Next.AnchorPoint =
                    Vector2.new(
                        0.5,
                        0.5
                    )

                Next.Position =
                    UDim2.fromScale(
                        0.5,
                        0.86
                    )

                Next.Size =
                    UDim2.fromScale(
                        0.78,
                        0.11
                    )

                Next.Font =
                    Enum.Font.Gotham

                Next.Text =
                    ""

                Next.TextColor3 =
                    Color3.fromRGB(
                        155,
                        155,
                        165
                    )

                Next.TextStrokeColor3 =
                    Color3.fromRGB(
                        8,
                        8,
                        10
                    )

                Next.TextStrokeTransparency =
                    0.55

                Next.TextScaled =
                    true

                Next.ZIndex =
                    2

                Next.Parent =
                    Root

                CTX.MusicLyricNext =
                    Next

------------------------------------------------
                -- BACK SIDE LYRICS
                ------------------------------------------------

                local BackSurface =
                    Billboard:Clone()

                BackSurface.Name =
                    "CART3R_IMMERSIVE_LYRICS_BACK"

                BackSurface.Face =
                    Enum.NormalId.Back

                BackSurface.Enabled =
                    Billboard.Enabled

                BackSurface.Parent =
                    Anchor

                CTX.MusicLyricBackSurface =
                    BackSurface

                local BackRoot =
                    BackSurface:
                        FindFirstChild(
                            "Root"
                        )

                CTX.MusicLyricBackRoot =
                    BackRoot

------------------------------------------------
                -- 保存背面所有歌词对象
                ------------------------------------------------

                if BackRoot then

                    CTX.MusicLyricBackCurrent =
                        BackRoot:
                            FindFirstChild(
                                "Current"
                            )

                    CTX.MusicLyricBackTranslation =
                        BackRoot:
                            FindFirstChild(
                                "Translation"
                            )

                    CTX.MusicLyricBackNext =
                        BackRoot:
                            FindFirstChild(
                                "Next"
                            )

                    CTX.MusicLyricBackGlowFar =
                        BackRoot:
                            FindFirstChild(
                                "CART3R_LyricGlowFar"
                            )

                    CTX.MusicLyricBackGlowNear =
                        BackRoot:
                            FindFirstChild(
                                "CART3R_LyricGlowNear"
                            )

                    CTX.MusicLyricBackAccent =
                        BackRoot:
                            FindFirstChild(
                                "Accent"
                            )

                    CTX.MusicLyricBackScale =
                        BackRoot:
                            FindFirstChildOfClass(
                                "UIScale"
                            )
                end

            end

        --------------------------------------------------------
        -- SAFE 3D LYRIC INIT
        -- 失败也不能拖死整个 CART3R
        --------------------------------------------------------

        local LyricInitSuccess,
            LyricInitError =
            pcall(
                CTX.Create3DLyricObject
            )

        if not LyricInitSuccess then

            warn(
                "[CART3R 3D LYRICS ERROR] "
                ..
                tostring(
                    LyricInitError
                )
            )

            CTX.Music3DLyrics.Enabled =
                false

        else

            print(
                "[CART3R] 3D lyrics object ready"
            )
        end

        --------------------------------------------------------
        -- CLEAR
        --------------------------------------------------------

        CTX.Clear3DLyrics =
            function()

                CTX.Music3DLyrics.Lyrics =
                    {}

                CTX.Music3DLyrics.CurrentIndex =
                    0

                CTX.Music3DLyrics.CurrentSongId =
                    nil

                CTX.Music3DLyrics.Loaded =
                    false

                CTX.Music3DLyrics.FixedCFrame =
                    nil

                if
                    CTX.MusicLyricBillboard
                then

                    CTX.MusicLyricBillboard.Enabled =
                        false
                end

                if
                    CTX.MusicLyricCurrent
                then

                    CTX.MusicLyricCurrent.Text =
                        ""
                end

                if
                    CTX.MusicLyricGlow
                then

                    CTX.MusicLyricGlow.Text =
                        ""
                end

if
                    CTX.MusicLyricGlowFar
                then

                    CTX.MusicLyricGlowFar.Text =
                        ""
                end

                if
                    CTX.MusicLyricGlowNear
                then

                    CTX.MusicLyricGlowNear.Text =
                        ""
                end

                if
                    CTX.MusicLyricTranslation
                then

                    CTX.MusicLyricTranslation.Text =
                        ""
                end

                if
                    CTX.MusicLyricNext
                then

                    CTX.MusicLyricNext.Text =
                        ""
                end
            end

        --------------------------------------------------------
        -- LOAD CURRENT SONG LYRICS
        --------------------------------------------------------

        CTX.Load3DLyrics =
            function(
                SongId,
                MusicGeneration
            )

                SongId =
                    tostring(
                        SongId
                        or
                        ""
                    )

                if SongId == "" then
                    return
                end

                CTX.Music3DLyrics.Generation +=
                    1

                local LyricGeneration =
                    CTX.Music3DLyrics.Generation

                CTX.Music3DLyrics.CurrentSongId =
                    SongId

                CTX.Music3DLyrics.Lyrics =
                    {}

                CTX.Music3DLyrics.CurrentIndex =
                    0

                CTX.Music3DLyrics.Loaded =
                    false

                if
                    CTX.MusicLyricCurrent
                then

                    CTX.MusicLyricCurrent.Text =
                        "正在获取歌词..."
                end

                if
                    CTX.MusicLyricBillboard
                then

                    CTX.MusicLyricBillboard.Enabled =
                        CTX.Music3DLyrics.Enabled
                end

                task.spawn(
                    function()

                        local Success,
                            Result =
                            pcall(
                                CTX.FetchNeteaseLyrics,
                                SongId
                            )

                        if
                            LyricGeneration
                            ~=
                            CTX.Music3DLyrics.Generation
                        then
                            return
                        end

                        if
                            MusicGeneration
                            and
                            MusicGeneration
                            ~=
                            CTX.MusicPlayGeneration
                        then
                            return
                        end

                        if
                            not Success
                            or
                            type(Result)
                            ~=
                            "table"
                        then

                            CTX.Music3DLyrics.Lyrics =
                                {}

                            CTX.Music3DLyrics.Loaded =
                                false

                            if
                                CTX.MusicLyricCurrent
                            then

                                CTX.MusicLyricCurrent.Text =
                                    "暂无同步歌词"
                            end

                            return
                        end

                        CTX.Music3DLyrics.Lyrics =
                            Result.lyrics
                            or
                            {}

                        CTX.Music3DLyrics.Source =
                            Result.source
                            or
                            "LRC"

                        CTX.Music3DLyrics.Loaded =
                            true

                        CTX.Music3DLyrics.CurrentIndex =
                            0

                        if
                            #CTX.Music3DLyrics.Lyrics
                            ==
                            0
                        then

                            if
                                CTX.MusicLyricCurrent
                            then

                                CTX.MusicLyricCurrent.Text =
                                    "纯音乐 / 暂无歌词"
                            end
                        end
                    end
                )
            end

        --------------------------------------------------------
        -- FIND ACTIVE LINE
        --------------------------------------------------------

        CTX.FindActiveLyricLine =
            function(
                Lyrics,
                Position
            )

                if
                    type(Lyrics)
                    ~=
                    "table"
                    or
                    #Lyrics
                    ==
                    0
                then
                    return 0
                end

                local Low = 1
                local High = #Lyrics
                local Result = 0

                while
                    Low
                    <=
                    High
                do

                    local Mid =
                        math.floor(
                            (
                                Low
                                +
                                High
                            )
                            /
                            2
                        )

                    if
                        Lyrics[Mid].start
                        <=
                        Position
                    then

                        Result =
                            Mid

                        Low =
                            Mid
                            +
                            1
                    else

                        High =
                            Mid
                            -
                            1
                    end
                end

                return Result
            end

        --------------------------------------------------------
        -- YRC KARAOKE RICHTEXT
        --------------------------------------------------------

        CTX.BuildKaraokeText =
            function(
                Line,
                Position
            )

                if
                    not
                    CTX.Music3DLyrics.Karaoke
                    or
                    type(Line.words)
                    ~=
                    "table"
                    or
                    #Line.words
                    ==
                    0
                then

                    return
                        CTX.EscapeLyricRichText(
                            Line.text
                        )
                end

                local Output = {}

                for _,
                    Word
                in ipairs(
                    Line.words
                )
                do

                    local Text =
                        CTX.EscapeLyricRichText(
                            Word.text
                        )

                    local Start =
                        Word.start
                        or
                        0

                    local Finish =
                        Start
                        +
                        (
                            Word.duration
                            or
                            0
                        )

                    if
                        Position
                        >=
                        Finish
                    then

                        Output[
                            #Output + 1
                        ] =
                            '<font color="#F5F5F8">'
                            ..
                            Text
                            ..
                            "</font>"

                    elseif
                        Position
                        >=
                        Start
                    then

                        Output[
                            #Output + 1
                        ] =
                            '<font color="#E01A3F">'
                            ..
                            Text
                            ..
                            "</font>"

                    else

                        Output[
                            #Output + 1
                        ] =
                            '<font color="#777780">'
                            ..
                            Text
                            ..
                            "</font>"
                    end
                end

                return
                    table.concat(
                        Output
                    )
            end

--============================================================
-- CART3R 2D SCREEN LYRICS
--============================================================

CTX.Music2DLyrics =
    CTX.Music2DLyrics
    or
    {
        Enabled = true,
    }

--------------------------------------------------------
-- PlayerGui
--------------------------------------------------------

local LyricPlayerGui =
    CTX.LocalPlayer:
        WaitForChild(
            "PlayerGui"
        )

--------------------------------------------------------
-- 防止重复执行产生两个歌词
--------------------------------------------------------

local Old2DLyrics =
    LyricPlayerGui:
        FindFirstChild(
            "CART3R_2D_LYRICS"
        )

if Old2DLyrics then

    Old2DLyrics:
        Destroy()
end

--------------------------------------------------------
-- ScreenGui
--------------------------------------------------------

local Lyric2DGui =
    Instance.new(
        "ScreenGui"
    )

Lyric2DGui.Name =
    "CART3R_2D_LYRICS"

Lyric2DGui.ResetOnSpawn =
    false

Lyric2DGui.IgnoreGuiInset =
    true

Lyric2DGui.DisplayOrder =
    999999

Lyric2DGui.Parent =
    LyricPlayerGui

CTX.Music2DLyricGui =
    Lyric2DGui


--------------------------------------------------------
-- ROOT
--------------------------------------------------------

local Lyric2DRoot =
    Instance.new(
        "Frame"
    )

Lyric2DRoot.Name =
    "Root"

Lyric2DRoot.AnchorPoint =
    Vector2.new(
        0.5,
        1
    )

Lyric2DRoot.Position =
    UDim2.new(
        0.5,
        0,
        1,
        CTX.IsMobile
        and
        -82
        or
        -95
    )

Lyric2DRoot.Size =
    UDim2.new(
        CTX.IsMobile
        and
        0.94
        or
        0.72,
        0,
        0,
        118
    )

Lyric2DRoot.BackgroundTransparency =
    1

Lyric2DRoot.Visible =
    false

Lyric2DRoot.Parent =
    Lyric2DGui


--------------------------------------------------------
-- 当前歌词远层辉光
--------------------------------------------------------

local Lyric2DGlow =
    Instance.new(
        "TextLabel"
    )

Lyric2DGlow.Name =
    "Glow"

Lyric2DGlow.BackgroundTransparency =
    1

Lyric2DGlow.Position =
    UDim2.fromOffset(
        0,
        15
    )

Lyric2DGlow.Size =
    UDim2.new(
        1,
        0,
        0,
        46
    )

Lyric2DGlow.Font =
    Enum.Font.GothamBold

Lyric2DGlow.TextSize =
    CTX.IsMobile
    and
    22
    or
    25

Lyric2DGlow.TextWrapped =
    true

Lyric2DGlow.TextXAlignment =
    Enum.TextXAlignment.Center

Lyric2DGlow.TextYAlignment =
    Enum.TextYAlignment.Center

Lyric2DGlow.TextColor3 =
    Color3.fromRGB(
        255,
        20,
        50
    )

Lyric2DGlow.TextStrokeColor3 =
    Color3.fromRGB(
        255,
        0,
        35
    )

Lyric2DGlow.TextStrokeTransparency =
    0.18

Lyric2DGlow.TextTransparency =
    0.68

Lyric2DGlow.ZIndex =
    1

Lyric2DGlow.Parent =
    Lyric2DRoot


--------------------------------------------------------
-- 当前歌词
--------------------------------------------------------

local Lyric2DCurrent =
    Instance.new(
        "TextLabel"
    )

Lyric2DCurrent.Name =
    "Current"

Lyric2DCurrent.BackgroundTransparency =
    1

Lyric2DCurrent.Position =
    UDim2.fromOffset(
        0,
        15
    )

Lyric2DCurrent.Size =
    UDim2.new(
        1,
        0,
        0,
        46
    )

Lyric2DCurrent.Font =
    Enum.Font.GothamBold

Lyric2DCurrent.TextSize =
    CTX.IsMobile
    and
    22
    or
    25

Lyric2DCurrent.TextWrapped =
    true

Lyric2DCurrent.RichText =
    true

Lyric2DCurrent.TextXAlignment =
    Enum.TextXAlignment.Center

Lyric2DCurrent.TextYAlignment =
    Enum.TextYAlignment.Center

Lyric2DCurrent.TextColor3 =
    Color3.fromRGB(
        245,
        245,
        248
    )

Lyric2DCurrent.TextStrokeColor3 =
    Color3.fromRGB(
        125,
        5,
        22
    )

Lyric2DCurrent.TextStrokeTransparency =
    0.42

Lyric2DCurrent.ZIndex =
    3

Lyric2DCurrent.Parent =
    Lyric2DRoot


--------------------------------------------------------
-- 翻译
--------------------------------------------------------

local Lyric2DTranslation =
    Instance.new(
        "TextLabel"
    )

Lyric2DTranslation.Name =
    "Translation"

Lyric2DTranslation.BackgroundTransparency =
    1

Lyric2DTranslation.Position =
    UDim2.fromOffset(
        0,
        59
    )

Lyric2DTranslation.Size =
    UDim2.new(
        1,
        0,
        0,
        23
    )

Lyric2DTranslation.Font =
    Enum.Font.GothamMedium

Lyric2DTranslation.TextSize =
    CTX.IsMobile
    and
    13
    or
    14

Lyric2DTranslation.TextWrapped =
    true

Lyric2DTranslation.TextXAlignment =
    Enum.TextXAlignment.Center

Lyric2DTranslation.TextColor3 =
    Color3.fromRGB(
        190,
        190,
        198
    )

Lyric2DTranslation.TextStrokeTransparency =
    0.65

Lyric2DTranslation.ZIndex =
    3

Lyric2DTranslation.Parent =
    Lyric2DRoot


--------------------------------------------------------
-- 下一句
--------------------------------------------------------

local Lyric2DNext =
    Instance.new(
        "TextLabel"
    )

Lyric2DNext.Name =
    "Next"

Lyric2DNext.BackgroundTransparency =
    1

Lyric2DNext.Position =
    UDim2.fromOffset(
        0,
        83
    )

Lyric2DNext.Size =
    UDim2.new(
        1,
        0,
        0,
        25
    )

Lyric2DNext.Font =
    Enum.Font.GothamMedium

Lyric2DNext.TextSize =
    CTX.IsMobile
    and
    13
    or
    14

Lyric2DNext.TextWrapped =
    true

Lyric2DNext.TextXAlignment =
    Enum.TextXAlignment.Center

Lyric2DNext.TextColor3 =
    Color3.fromRGB(
        125,
        125,
        135
    )

Lyric2DNext.TextStrokeTransparency =
    0.75

Lyric2DNext.ZIndex =
    2

Lyric2DNext.Parent =
    Lyric2DRoot


--------------------------------------------------------
-- 运行循环
--------------------------------------------------------

local Lyric2DConnection

Lyric2DConnection =
    CTX.RunService.RenderStepped:
        Connect(
            function()

                ------------------------------------------------
                -- 卸载
                ------------------------------------------------

                if
                    CTX.Unloaded
                    or
                    Library.Unloaded
                then

                    if Lyric2DConnection then
                        Lyric2DConnection:
                            Disconnect()
                    end

                    if
                        Lyric2DGui
                        and
                        Lyric2DGui.Parent
                    then

                        Lyric2DGui:
                            Destroy()
                    end

                    return
                end


                ------------------------------------------------
                -- 状态
                ------------------------------------------------

                local State =
                    CTX.Music3DLyrics

                if
                    not CTX.Music2DLyrics.Enabled
                    or
                    not State
                    or
                    not State.Loaded
                    or
                    not CTX.MusicState.CurrentVideoId
                then

                    Lyric2DRoot.Visible =
                        false

                    return
                end


                local Sound =
                    CTX.MusicSound

                if not Sound then

                    Lyric2DRoot.Visible =
                        false

                    return
                end


                ------------------------------------------------
                -- 当前播放时间
                ------------------------------------------------

                local Position =
                    tonumber(
                        Sound.TimePosition
                    )
                    or
                    0

                local Lyrics =
                    State.Lyrics

                local Index =
                    CTX.FindActiveLyricLine(
                        Lyrics,
                        Position
                    )


                ------------------------------------------------
                -- 显示
                ------------------------------------------------

                Lyric2DRoot.Visible =
                    true


                ------------------------------------------------
                -- 歌曲还没进入第一句
                ------------------------------------------------

                if Index <= 0 then

                    Lyric2DCurrent.Text =
                        "♪"

                    Lyric2DGlow.Text =
                        "♪"

                    Lyric2DTranslation.Text =
                        ""

                    Lyric2DNext.Text =
                        Lyrics[1]
                        and
                        tostring(
                            Lyrics[1].text
                            or
                            ""
                        )
                        or
                        ""

                    return
                end


                local Line =
                    Lyrics[Index]

                if not Line then
                    return
                end

                local NextLine =
                    Lyrics[
                        Index + 1
                    ]


                ------------------------------------------------
                -- 逐字歌词
                ------------------------------------------------

                Lyric2DCurrent.Text =
                    CTX.BuildKaraokeText(
                        Line,
                        Position
                    )

                Lyric2DGlow.Text =
                    tostring(
                        Line.text
                        or
                        ""
                    )


                ------------------------------------------------
                -- 翻译
                ------------------------------------------------

                if
                    State.ShowTranslation
                    and
                    Line.translation
                    and
                    Line.translation ~= ""
                then

                    Lyric2DTranslation.Text =
                        tostring(
                            Line.translation
                        )

                    Lyric2DTranslation.Visible =
                        true

                else

                    Lyric2DTranslation.Text =
                        ""

                    Lyric2DTranslation.Visible =
                        false
                end


                ------------------------------------------------
                -- 下一句
                ------------------------------------------------

                Lyric2DNext.Text =
                    NextLine
                    and
                    tostring(
                        NextLine.text
                        or
                        ""
                    )
                    or
                    ""


                ------------------------------------------------
                -- 红色循环呼吸辉光
                ------------------------------------------------

                local Pulse =
                    (
                        math.sin(
                            os.clock()
                            *
                            2.6
                        )
                        +
                        1
                    )
                    *
                    0.5

                Lyric2DGlow.TextTransparency =
                    0.70
                    -
                    Pulse
                    *
                    0.22

                Lyric2DGlow.TextStrokeTransparency =
                    0.32
                    -
                    Pulse
                    *
                    0.18

                Lyric2DCurrent.TextStrokeTransparency =
                    0.52
                    -
                    Pulse
                    *
                    0.20
            end
        )

        --------------------------------------------------------
        -- NEW LINE POSITION
        --------------------------------------------------------

        --------------------------------------------------------
        -- SMART 3D LYRIC POSITION
        -- 墙壁检测 + 实体避让 + 安全随机位置
        --------------------------------------------------------

        CTX.UpdateLyricScatter =
            function()

                local Camera =
                    workspace.CurrentCamera

                if not Camera then
                    return
                end

                local Players =
                    game:GetService(
                        "Players"
                    )

                local LocalPlayer =
                    Players.LocalPlayer

                local Character =
                    LocalPlayer
                    and
                    LocalPlayer.Character

                local Distance =
                    CTX.Music3DLyrics.Distance
                    or
                    10


                ------------------------------------------------
                -- RAYCAST
                -- 排除自己和歌词透明 Part
                ------------------------------------------------

                local RayParams =
                    RaycastParams.new()

                RayParams.FilterType =
                    Enum.RaycastFilterType.Exclude

                local RayExclude = {}

                if Character then

                    RayExclude[
                        #RayExclude + 1
                    ] =
                        Character
                end

                if
                    CTX.MusicLyricAnchor
                then

                    RayExclude[
                        #RayExclude + 1
                    ] =
                        CTX.MusicLyricAnchor
                end

                RayParams.FilterDescendantsInstances =
                    RayExclude

                RayParams.IgnoreWater =
                    true


                ------------------------------------------------
                -- OVERLAP
                -- 用来检查歌词位置附近有没有玩家/NPC/实体
                ------------------------------------------------

                local OverlapParamsObject =
                    OverlapParams.new()

                OverlapParamsObject.FilterType =
                    Enum.RaycastFilterType.Exclude

                OverlapParamsObject.FilterDescendantsInstances =
                    RayExclude


                ------------------------------------------------
                -- 判断一个 Part 是否属于实体
                ------------------------------------------------

                local function IsEntityPart(Part)

                    if
                        not Part
                        or
                        not Part:IsA(
                            "BasePart"
                        )
                    then
                        return false
                    end


                    ------------------------------------------------
                    -- 玩家 / NPC
                    ------------------------------------------------

                    local Model =
                        Part:
                            FindFirstAncestorOfClass(
                                "Model"
                            )

                    if Model then

                        local Humanoid =
                            Model:
                                FindFirstChildOfClass(
                                    "Humanoid"
                                )

                        if Humanoid then

                            ------------------------------------------------
                            -- 自己已经排除了
                            ------------------------------------------------

                            if
                                Model
                                ~=
                                Character
                            then

                                return true
                            end
                        end
                    end


                    ------------------------------------------------
                    -- 活动实体 / 可移动物体
                    -- 非 Anchored 的物理物体也避开
                    ------------------------------------------------

                    if
                        not Part.Anchored
                        and
                        Part.CanCollide
                    then

                        return true
                    end


                    return false
                end


                ------------------------------------------------
                -- 检测目标位置有没有实体
                ------------------------------------------------

                local function PositionHasEntity(
                    TargetCFrame
                )

                    local Success,
                        Parts =
                        pcall(
                            function()

                                return
                                    workspace:
                                        GetPartBoundsInBox(
                                            TargetCFrame,

                                            Vector3.new(
                                                8.5,
                                                3.6,
                                                2.0
                                            ),

                                            OverlapParamsObject
                                        )
                            end
                        )

                    if
                        not Success
                        or
                        type(Parts)
                        ~=
                        "table"
                    then

                        return false
                    end

                    for _,
                        Part
                    in ipairs(
                        Parts
                    )
                    do

                        if
                            IsEntityPart(
                                Part
                            )
                        then

                            return true
                        end
                    end

                    return false
                end


                ------------------------------------------------
                -- 最多随机尝试 10 次
                ------------------------------------------------

                local BestCFrame =
                    nil

                for Attempt = 1, 10 do

                    ------------------------------------------------
                    -- 左右随机
                    ------------------------------------------------

                    local ScatterX =
                        math.random(
                            -60,
                            60
                        )
                        /
                        10


                    ------------------------------------------------
                    -- 上下限制较小
                    -- 防止歌词跑到头顶
                    ------------------------------------------------

                    local ScatterY =
                        math.random(
                            -8,
                            8
                        )
                        /
                        10


                    ------------------------------------------------
                    -- 前后随机
                    ------------------------------------------------

                    local ScatterZ =
                        math.random(
                            -35,
                            30
                        )
                        /
                        10


                    CTX.Music3DLyrics.ScatterX =
                        ScatterX

                    CTX.Music3DLyrics.ScatterY =
                        ScatterY

                    CTX.Music3DLyrics.ScatterZ =
                        ScatterZ


                    ------------------------------------------------
                    -- 原始随机目标
                    ------------------------------------------------

                    local RawCFrame =
                        Camera.CFrame
                        *
                        CFrame.new(
                            ScatterX,
                            ScatterY,

                            -Distance
                            +
                            ScatterZ
                        )

                    local CameraPosition =
                        Camera.CFrame.Position

                    local TargetPosition =
                        RawCFrame.Position

                    local Direction =
                        TargetPosition
                        -
                        CameraPosition

                    local DirectionMagnitude =
                        Direction.Magnitude


                    ------------------------------------------------
                    -- 防止异常零向量
                    ------------------------------------------------

                    if
                        DirectionMagnitude
                        >
                        0.1
                    then

                        local UnitDirection =
                            Direction.Unit


                        ------------------------------------------------
                        -- WALL CHECK
                        -- 从相机射线到歌词目标
                        ------------------------------------------------

                        local RayResult =
                            workspace:
                                Raycast(
                                    CameraPosition,
                                    Direction,
                                    RayParams
                                )


                        ------------------------------------------------
                        -- 如果中间撞墙
                        -- 把歌词拉到墙前 1.8 Stud
                        ------------------------------------------------

                        if RayResult then

                            local HitDistance =
                                (
                                    RayResult.Position
                                    -
                                    CameraPosition
                                ).Magnitude

                            local SafeDistance =
                                math.max(
                                    4.5,

                                    HitDistance
                                    -
                                    1.8
                                )

                            ------------------------------------------------
                            -- 不允许超过原来的目标距离
                            ------------------------------------------------

                            SafeDistance =
                                math.min(
                                    SafeDistance,
                                    DirectionMagnitude
                                )

                            TargetPosition =
                                CameraPosition
                                +
                                UnitDirection
                                *
                                SafeDistance
                        end


                        ------------------------------------------------
                        -- 按生成那一刻的方向固定
                        ------------------------------------------------

                        local CandidateCFrame =
                            CFrame.lookAt(
                                TargetPosition,
                                CameraPosition
                            )


                        ------------------------------------------------
                        -- ENTITY CHECK
                        ------------------------------------------------

                        local HasEntity =
                            PositionHasEntity(
                                CandidateCFrame
                            )


                        ------------------------------------------------
                        -- 没实体就接受这个位置
                        ------------------------------------------------

                        if
                            not HasEntity
                        then

                            BestCFrame =
                                CandidateCFrame

                            break
                        end
                    end
                end


                ------------------------------------------------
                -- 10 次都找不到位置
                -- 使用安全兜底位置
                ------------------------------------------------

                if not BestCFrame then

                    local FallbackPosition =
                        (
                            Camera.CFrame
                            *
                            CFrame.new(
                                0,
                                0,
                                -math.min(
                                    Distance,
                                    7
                                )
                            )
                        ).Position

                    ------------------------------------------------
                    -- 兜底也检测墙
                    ------------------------------------------------

                    local FallbackDirection =
                        FallbackPosition
                        -
                        Camera.CFrame.Position

                    local Hit =
                        workspace:
                            Raycast(
                                Camera.CFrame.Position,
                                FallbackDirection,
                                RayParams
                            )

                    if Hit then

                        local UnitDirection =
                            FallbackDirection.Unit

                        local HitDistance =
                            (
                                Hit.Position
                                -
                                Camera.CFrame.Position
                            ).Magnitude

                        local SafeDistance =
                            math.max(
                                3.5,
                                HitDistance
                                -
                                1.5
                            )

                        FallbackPosition =
                            Camera.CFrame.Position
                            +
                            UnitDirection
                            *
                            SafeDistance
                    end

                    BestCFrame =
                        CFrame.lookAt(
                            FallbackPosition,
                            Camera.CFrame.Position
                        )
                end


                ------------------------------------------------
                -- 最终位置
                ------------------------------------------------

                CTX.Music3DLyrics.FixedCFrame =
                    BestCFrame
            end

        --------------------------------------------------------
        -- WRAP PLAY FUNCTION
        -- 不修改原来的播放器主体
        --------------------------------------------------------

        local CART3R_BasePlayNeteaseResult =
            CTX.PlayNeteaseResult

        CTX.PlayNeteaseResult =
            function(
                Result,
                Index
            )

                CART3R_BasePlayNeteaseResult(
                    Result,
                    Index
                )

                local Generation =
                    CTX.MusicPlayGeneration

                if
                    Result
                    and
                    Result.id
                then

                    CTX.Load3DLyrics(
                        Result.id,
                        Generation
                    )
                end
            end

        CTX.PlayPipedResult =
            CTX.PlayNeteaseResult

        --------------------------------------------------------
        -- WRAP STOP
        --------------------------------------------------------

        local CART3R_BaseStopMusic =
            CTX.StopMusic

        CTX.StopMusic =
            function()

                CART3R_BaseStopMusic()

                CTX.Clear3DLyrics()
            end

        --------------------------------------------------------
        -- UI SETTINGS
        --------------------------------------------------------

        MusicRight:
            AddDivider(
                "3D 沉浸歌词"
            )

        MusicRight:
            AddToggle(
                "Music3DLyricsEnabled",

                {
                    Text =
                        "启用 3D 悬浮歌词",

                    Default =
                        true,

                    Callback =
                        function(Value)

                            CTX.Music3DLyrics.Enabled =
                                Value
                                ==
                                true

                            if
                                CTX.MusicLyricBillboard
                            then

                                CTX.MusicLyricBillboard.Enabled =
                                    CTX.Music3DLyrics.Enabled
                                    and
                                    CTX.MusicState.CurrentVideoId
                                    ~=
                                    nil
                            end

if
                                CTX.MusicLyricBackSurface
                            then

                                CTX.MusicLyricBackSurface.Enabled =
                                    CTX.Music3DLyrics.Enabled
                                    and
                                    CTX.MusicState.CurrentVideoId
                                    ~=
                                    nil
                            end

                        end,
                }
            )

MusicRight:
    AddToggle(
        "Music2DLyricsEnabled",

        {
            Text =
                "启用 2D 屏幕歌词",

            Default =
                true,

            Callback =
                function(Value)

                    CTX.Music2DLyrics.Enabled =
                        Value == true

                    if
                        CTX.Music2DLyricGui
                        and
                        CTX.Music2DLyricGui:
                            FindFirstChild(
                                "Root"
                            )
                    then

                        CTX.Music2DLyricGui.Root.Visible =
                            Value == true
                            and
                            CTX.Music3DLyrics.Loaded
                            and
                            CTX.MusicState.CurrentVideoId
                            ~= nil
                    end

                end,
        }
    )

        MusicRight:
            AddDropdown(
                "Music3DLyricsMode",

                {
                    Values = {
                        "沉浸散布",
                        "跟随视角",
                        "世界固定",
                    },

                    Default = 1,

                    Multi = false,

                    Text =
                        "歌词空间模式",

                    Callback =
                        function(Value)

                            CTX.Music3DLyrics.Mode =
                                Value

                            CTX.Music3DLyrics.FixedCFrame =
                                nil

                            CTX.UpdateLyricScatter()
                        end,
                }
            )

        MusicRight:
            AddSlider(
                "Music3DLyricsDistance",

                {
                    Text =
                        "歌词距离",

                    Default =
                        10,

                    Min =
                        6,

                    Max =
                        20,

                    Rounding =
                        0,

                    Suffix =
                        " Stud",

                    Callback =
                        function(Value)

                            CTX.Music3DLyrics.Distance =
                                tonumber(Value)
                                or
                                10
                        end,
                }
            )

        MusicRight:
            AddSlider(
                "Music3DLyricsScale",

                {
                    Text =
                        "歌词大小",

                    Default =
                        100,

                    Min =
                        65,

                    Max =
                        150,

                    Rounding =
                        0,

                    Suffix =
                        "%",

                    Callback =
                        function(Value)

                            CTX.Music3DLyrics.Scale =
                                tonumber(Value)
                                or
                                100
                        end,
                }
            )

        MusicRight:
            AddToggle(
                "Music3DKaraoke",

                {
                    Text =
                        "逐字卡拉 OK",

                    Default =
                        true,

                    Callback =
                        function(Value)

                            CTX.Music3DLyrics.Karaoke =
                                Value
                                ==
                                true
                        end,
                }
            )

        MusicRight:
            AddToggle(
                "Music3DTranslation",

                {
                    Text =
                        "显示翻译歌词",

                    Default =
                        true,

                    Callback =
                        function(Value)

                            CTX.Music3DLyrics.ShowTranslation =
                                Value
                                ==
                                true
                        end,
                }
            )

        --------------------------------------------------------
        -- RENDER LOOP
        --------------------------------------------------------

        task.spawn(
            function()

                local RunService =
                    CTX.RunService

                local Connection

                Connection =
                    RunService.RenderStepped:
                        Connect(
                            function(DeltaTime)

                                if
                                    CTX.Unloaded
                                    or
                                    Library.Unloaded
                                then

                                    if Connection then

                                        Connection:
                                            Disconnect()

                                    end

                                    if
                                        CTX.MusicLyricAnchor
                                    then

                                        pcall(
                                            function()

                                                CTX.MusicLyricAnchor:
                                                    Destroy()

                                            end
                                        )
                                    end

                                    return
                                end

                                local State =
                                    CTX.Music3DLyrics

                                local Billboard =
                                    CTX.MusicLyricBillboard

                                local Anchor =
                                    CTX.MusicLyricAnchor

                                if
                                    not Billboard
                                    or
                                    not Anchor
                                    or
                                    not Anchor.Parent
                                then
                                    return
                                end

                                if
                                    not State.Enabled
                                then

                                    Billboard.Enabled =
                                        false

                                    return
                                end

                                if
                                    not
                                    CTX.MusicState.CurrentVideoId
                                then

                                    Billboard.Enabled =
                                        false

                                    return
                                end

                                Billboard.Enabled =
                                    true

                                ------------------------------------------------
                                -- SIZE
                                ------------------------------------------------

                                local UserScale =
                                    (
                                        State.Scale
                                        or
                                        100
                                    )
                                    /
                                    100

                                if
                                    CTX.MusicLyricUIScale
                                then

                                    CTX.MusicLyricUIScale.Scale =
                                        UserScale
                                end

                                ------------------------------------------------
                                -- CAMERA
                                ------------------------------------------------

                                local Camera =
                                    workspace.CurrentCamera

                                if not Camera then
                                    return
                                end

                                local Distance =
                                    State.Distance
                                    or
                                    10

                                ------------------------------------------------
                                -- AUDIO
                                ------------------------------------------------

                                local Sound =
                                    CTX.MusicSound

                                local Position =
                                    Sound
                                    and
                                    (
                                        tonumber(
                                            Sound.TimePosition
                                        )
                                        or
                                        0
                                    )
                                    or
                                    0

                                ------------------------------------------------
                                -- LINE
                                ------------------------------------------------

                                local Lyrics =
                                    State.Lyrics

                                local Index =
                                    CTX.FindActiveLyricLine(
                                        Lyrics,
                                        Position
                                    )

                                if
                                    Index
                                    ~=
                                    State.CurrentIndex
                                then

                                    State.CurrentIndex =
                                        Index

                                    State.LastLineChange =
                                        os.clock()

                                    if
                                        State.Mode
                                        ==
                                        "沉浸散布"
                                    then

                                        CTX.UpdateLyricScatter()

                                    elseif
                                        State.Mode
                                        ==
                                        "世界固定"
                                    then

                                        State.FixedCFrame =
                                            Camera.CFrame
                                            *
                                            CFrame.new(
                                                0,
                                                0,
                                                -Distance
                                            )
                                    end
                                end

                                ------------------------------------------------
                                -- POSITION
                                ------------------------------------------------

                                local TargetCFrame

                                if
                                    State.Mode
                                    ==
                                    "跟随视角"
                                then

                                    local Float =
                                        math.sin(
                                            os.clock()
                                            *
                                            1.45
                                        )
                                        *
                                        0.10

                                    TargetCFrame =
                                        Camera.CFrame
                                        *
                                        CFrame.new(
                                            0,
                                            -0.15
                                            +
                                            Float,
                                            -Distance
                                        )

                                elseif
                                    State.Mode
                                    ==
                                    "世界固定"
                                then

                                    if
                                        not
                                        State.FixedCFrame
                                    then

                                        State.FixedCFrame =
                                            Camera.CFrame
                                            *
                                            CFrame.new(
                                                0,
                                                0,
                                                -Distance
                                            )
                                    end

                                    TargetCFrame =
                                        State.FixedCFrame

                                else

                                    if
                                        not
                                        State.FixedCFrame
                                    then

                                        CTX.UpdateLyricScatter()
                                    end

                                    TargetCFrame =
                                        State.FixedCFrame
                                end

                                if TargetCFrame then

                                    if
                                        State.Mode
                                        ==
                                        "跟随视角"
                                    then

                                        Anchor.CFrame =
                                            Anchor.CFrame:
                                                Lerp(
                                                    TargetCFrame,
                                                    math.clamp(
                                                        DeltaTime
                                                        *
                                                        8,

                                                        0,

                                                        1
                                                    )
                                                )
                                    else

                                        Anchor.CFrame =
                                            TargetCFrame
                                    end
                                end

                                ------------------------------------------------
                                -- NO LYRIC YET
                                ------------------------------------------------

                                if
                                    not State.Loaded
                                then
                                    return
                                end

                                if
                                    Index
                                    <=
                                    0
                                then

                                    if
                                        CTX.MusicLyricCurrent
                                    then

                                        CTX.MusicLyricCurrent.Text =
                                            "♪"
                                    end

                                    if
                                        CTX.MusicLyricGlow
                                    then

                                        CTX.MusicLyricGlow.Text =
                                            "♪"
                                    end

                                    if
                                        CTX.MusicLyricNext
                                        and
                                        Lyrics[1]
                                    then

                                        CTX.MusicLyricNext.Text =
                                            tostring(
                                                Lyrics[1].text
                                                or
                                                ""
                                            )
                                    end

                                    return
                                end

                                local Line =
                                    Lyrics[Index]

                                if not Line then
                                    return
                                end

                                local NextLine =
                                    Lyrics[
                                        Index + 1
                                    ]

                                ------------------------------------------------
                                -- RICH KARAOKE
                                ------------------------------------------------

                                local RichText =
                                    CTX.BuildKaraokeText(
                                        Line,
                                        Position
                                    )

                                if
                                    CTX.MusicLyricCurrent
                                then

                                    CTX.MusicLyricCurrent.Text =
                                        RichText
                                end

                                if
                                    CTX.MusicLyricGlow
                                then

                                    CTX.MusicLyricGlow.Text =
                                        CTX.EscapeLyricRichText(
                                            Line.text
                                        )
                                end

                                ------------------------------------------------
                                -- TRANSLATION
                                ------------------------------------------------

                                if
                                    CTX.MusicLyricTranslation
                                then

                                    if
                                        State.ShowTranslation
                                        and
                                        Line.translation
                                        and
                                        Line.translation
                                        ~=
                                        ""
                                    then

                                        CTX.MusicLyricTranslation.Text =
                                            tostring(
                                                Line.translation
                                            )

                                        CTX.MusicLyricTranslation.Visible =
                                            true

                                    else

                                        CTX.MusicLyricTranslation.Text =
                                            ""

                                        CTX.MusicLyricTranslation.Visible =
                                            false
                                    end
                                end

                                ------------------------------------------------
                                -- NEXT
                                ------------------------------------------------

                                if
                                    CTX.MusicLyricNext
                                then

                                    CTX.MusicLyricNext.Text =
                                        NextLine
                                        and
                                        tostring(
                                            NextLine.text
                                            or
                                            ""
                                        )
                                        or
                                        ""
                                end

                                ------------------------------------------------
                                -- ENTER BOUNCE
                                ------------------------------------------------

                                local SinceChange =
                                    os.clock()
                                    -
                                    (
                                        State.LastLineChange
                                        or
                                        0
                                    )

                                local EnterScale = 1

                                if
                                    SinceChange
                                    <
                                    0.34
                                then

                                    local T =
                                        math.clamp(
                                            SinceChange
                                            /
                                            0.34,

                                            0,

                                            1
                                        )

                                    EnterScale =
                                        0.82
                                        +
                                        T
                                        *
                                        0.18
                                        +
                                        math.sin(
                                            T
                                            *
                                            math.pi
                                        )
                                        *
                                        0.10
                                end

                                ------------------------------------------------
                                -- LOUDNESS / BEAT
                                ------------------------------------------------

                                local Loudness =
                                    Sound
                                    and
                                    (
                                        tonumber(
                                            Sound.PlaybackLoudness
                                        )
                                        or
                                        0
                                    )
                                    or
                                    0

                                local Beat =
                                    math.clamp(
                                        Loudness
                                        /
                                        650,

                                        0,

                                        1
                                    )

                                if
                                    Sound
                                    and
                                    Sound.Playing
                                    and
                                    Loudness
                                    <=
                                    0
                                then

                                    Beat =
                                        (
                                            math.sin(
                                                os.clock()
                                                *
                                                6.5
                                            )
                                            +
                                            1
                                        )
                                        *
                                        0.025
                                end

                                if
                                    CTX.MusicLyricUIScale
                                then

                                    CTX.MusicLyricUIScale.Scale =
                                        EnterScale
                                        *
                                        (
                                            1
                                            +
                                            Beat
                                            *
                                            0.045
                                        )
                                end

                                ------------------------------------------------
                                -- CART3R CRIMSON GLOW
                                -- 红色循环辉光 + 音乐节奏
                                ------------------------------------------------

                                local GlowTime =
                                    os.clock()

                                local GlowPulse =
                                    (
                                        math.sin(
                                            GlowTime
                                            *
                                            2.25
                                        )
                                        +
                                        1
                                    )
                                    *
                                    0.5

                                ------------------------------------------------
                                -- CART3R 红色呼吸范围
                                ------------------------------------------------

                                local R =
                                    205
                                    +
                                    math.floor(
                                        50
                                        *
                                        GlowPulse
                                    )

                                local G =
                                    10
                                    +
                                    math.floor(
                                        40
                                        *
                                        GlowPulse
                                    )

                                local B =
                                    25
                                    +
                                    math.floor(
                                        45
                                        *
                                        GlowPulse
                                    )

                                local GlowColor =
                                    Color3.fromRGB(
                                        R,
                                        G,
                                        B
                                    )

                                local MusicGlow =
                                    math.clamp(
                                        Beat,
                                        0,
                                        1
                                    )

------------------------------------------------
                                -- REAL UIShadow MUSIC REACT
                                ------------------------------------------------

                                if
                                    CTX.MusicLyricRealGlowFar
                                then

                                    local Shadow =
                                        CTX.MusicLyricRealGlowFar

                                    Shadow.Color =
                                        GlowColor

                                    Shadow.Transparency =
                                        math.clamp(
                                            0.68
                                            -
                                            GlowPulse
                                            *
                                            0.10
                                            -
                                            MusicGlow
                                            *
                                            0.20,

                                            0.30,
                                            0.75
                                        )

                                    Shadow.BlurRadius =
                                        UDim.new(
                                            0,

                                            26
                                            +
                                            GlowPulse
                                            *
                                            8
                                            +
                                            MusicGlow
                                            *
                                            10
                                        )
                                end


                                if
                                    CTX.MusicLyricRealGlowNear
                                then

                                    local Shadow =
                                        CTX.MusicLyricRealGlowNear

                                    Shadow.Color =
                                        Color3.fromRGB(
                                            math.min(
                                                255,
                                                R + 10
                                            ),

                                            math.min(
                                                255,
                                                G + 10
                                            ),

                                            math.min(
                                                255,
                                                B + 10
                                            )
                                        )

                                    Shadow.Transparency =
                                        math.clamp(
                                            0.38
                                            -
                                            GlowPulse
                                            *
                                            0.08
                                            -
                                            MusicGlow
                                            *
                                            0.18,

                                            0.10,
                                            0.45
                                        )

                                    Shadow.BlurRadius =
                                        UDim.new(
                                            0,

                                            12
                                            +
                                            GlowPulse
                                            *
                                            5
                                            +
                                            MusicGlow
                                            *
                                            7
                                        )
                                end

                                ------------------------------------------------
                                -- 远层辉光
                                ------------------------------------------------

                                if
                                    CTX.MusicLyricGlowFar
                                then

                                    local Far =
                                        CTX.MusicLyricGlowFar

                                    Far.Text =
                                        tostring(
                                            Line.text
                                            or
                                            ""
                                        )

                                    Far.TextColor3 =
                                        GlowColor

                                    Far.TextStrokeColor3 =
                                        GlowColor

                                    Far.TextTransparency =
    math.clamp(
        0.48
        -
        GlowPulse
        *
        0.12
        -
        MusicGlow
        *
        0.20,

        0.15,
        0.52
    )

                                    Far.TextStrokeTransparency =
    math.clamp(
        0.30
        -
        GlowPulse
        *
        0.10
        -
        MusicGlow
        *
        0.16,

        0.03,
        0.34
    )
                                end

                                ------------------------------------------------
                                -- 近层辉光
                                ------------------------------------------------

                                if
                                    CTX.MusicLyricGlowNear
                                then

                                    local Near =
                                        CTX.MusicLyricGlowNear

                                    Near.Text =
                                        tostring(
                                            Line.text
                                            or
                                            ""
                                        )

                                    Near.TextColor3 =
                                        Color3.fromRGB(
                                            math.min(
                                                255,
                                                R + 8
                                            ),

                                            math.min(
                                                255,
                                                G + 8
                                            ),

                                            math.min(
                                                255,
                                                B + 8
                                            )
                                        )

                                    Near.TextStrokeColor3 =
                                        GlowColor

                                    Near.TextTransparency =
    math.clamp(
        0.25
        -
        GlowPulse
        *
        0.08
        -
        MusicGlow
        *
        0.12,

        0.03,
        0.28
    )

                                    Near.TextStrokeTransparency =
    math.clamp(
        0.16
        -
        GlowPulse
        *
        0.06
        -
        MusicGlow
        *
        0.08,

        0.01,
        0.18
    )
                                end

                                ------------------------------------------------
                                -- 远层呼吸大小
                                ------------------------------------------------

                                if
                                    CTX.MusicLyricGlowFarScale
                                then

                                    CTX.MusicLyricGlowFarScale.Scale =
    1.16
    +
    GlowPulse
    *
    0.06
    +
    MusicGlow
    *
    0.08
                                end

                                ------------------------------------------------
                                -- 近层呼吸大小
                                ------------------------------------------------

                                if
                                    CTX.MusicLyricGlowNearScale
                                then

                                    CTX.MusicLyricGlowNearScale.Scale =
    1.08
    +
    GlowPulse
    *
    0.035
    +
    MusicGlow
    *
    0.05
                                end

                                ------------------------------------------------
                                -- 主歌词红色亮边
                                ------------------------------------------------

                                if
                                    CTX.MusicLyricCurrent
                                then

                                    CTX.MusicLyricCurrent.TextStrokeColor3 =
                                        Color3.fromRGB(
                                            math.floor(
                                                30
                                                +
                                                45
                                                *
                                                GlowPulse
                                            ),

                                            5,

                                            math.floor(
                                                10
                                                +
                                                10
                                                *
                                                GlowPulse
                                            )
                                        )
                                end

                                ------------------------------------------------
                                -- 下方红色光条
                                ------------------------------------------------

                                if
                                    CTX.MusicLyricAccent
                                then

                                    CTX.MusicLyricAccent.BackgroundColor3 =
                                        GlowColor

                                    CTX.MusicLyricAccent.BackgroundTransparency =
                                        math.clamp(
                                            0.12
                                            -
                                            MusicGlow
                                            *
                                            0.08,

                                            0.02,
                                            0.16
                                        )

                                    CTX.MusicLyricAccent.Size =
                                        UDim2.fromScale(
                                            0.12
                                            +
                                            GlowPulse
                                            *
                                            0.025
                                            +
                                            MusicGlow
                                            *
                                            0.09,

                                            0.016
                                            +
                                            MusicGlow
                                            *
                                            0.008
                                        )
                                end


                                ------------------------------------------------
                                -- END FADE
                                ------------------------------------------------

                                local LineFinish =
                                    Line.finish
                                    or
                                    (
                                        Line.start
                                        +
                                        Line.duration
                                    )

                                local Remaining =
                                    LineFinish
                                    -
                                    Position

                                local Fade = 0

                                if
                                    Remaining
                                    <
                                    0.22
                                then

                                    Fade =
                                        1
                                        -
                                        math.clamp(
                                            Remaining
                                            /
                                            0.22,

                                            0,

                                            1
                                        )
                                end

                                if
                                    CTX.MusicLyricCurrent
                                then

                                    CTX.MusicLyricCurrent.TextTransparency =
                                        Fade
                                        *
                                        0.35

                                    CTX.MusicLyricCurrent.TextStrokeTransparency =
                                        0.20
                                        +
                                        Fade
                                        *
                                        0.45
                                end

                                ------------------------------------------------
                                -- FLOAT
                                ------------------------------------------------

                                if
                                    CTX.MusicLyricRoot
                                then

                                    CTX.MusicLyricRoot.Position =
                                        UDim2.fromScale(
                                            0,

                                            math.sin(
                                                os.clock()
                                                *
                                                1.1
                                            )
                                            *
                                            0.008
                                        )
                                end

------------------------------------------------
                                -- BACK SIDE SYNC
                                -- 同步背面的歌词、翻译、辉光、动画
                                ------------------------------------------------

                                local BackSurface =
                                    CTX.MusicLyricBackSurface

                                if BackSurface then

                                    ------------------------------------------------
                                    -- 和正面一起显示 / 隐藏
                                    ------------------------------------------------

                                    BackSurface.Enabled =
                                        Billboard.Enabled


                                    ------------------------------------------------
                                    -- 当前歌词
                                    ------------------------------------------------

                                    if
                                        CTX.MusicLyricBackCurrent
                                        and
                                        CTX.MusicLyricCurrent
                                    then

                                        local Back =
                                            CTX.MusicLyricBackCurrent

                                        local Front =
                                            CTX.MusicLyricCurrent

                                        Back.Text =
                                            Front.Text

                                        Back.Visible =
                                            Front.Visible

                                        Back.TextColor3 =
                                            Front.TextColor3

                                        Back.TextTransparency =
                                            Front.TextTransparency

                                        Back.TextStrokeColor3 =
                                            Front.TextStrokeColor3

                                        Back.TextStrokeTransparency =
                                            Front.TextStrokeTransparency
                                    end


                                    ------------------------------------------------
                                    -- 翻译歌词
                                    ------------------------------------------------

                                    if
                                        CTX.MusicLyricBackTranslation
                                        and
                                        CTX.MusicLyricTranslation
                                    then

                                        local Back =
                                            CTX.MusicLyricBackTranslation

                                        local Front =
                                            CTX.MusicLyricTranslation

                                        Back.Text =
                                            Front.Text

                                        Back.Visible =
                                            Front.Visible

                                        Back.TextColor3 =
                                            Front.TextColor3

                                        Back.TextTransparency =
                                            Front.TextTransparency

                                        Back.TextStrokeColor3 =
                                            Front.TextStrokeColor3

                                        Back.TextStrokeTransparency =
                                            Front.TextStrokeTransparency
                                    end


                                    ------------------------------------------------
                                    -- 下一句歌词
                                    ------------------------------------------------

                                    if
                                        CTX.MusicLyricBackNext
                                        and
                                        CTX.MusicLyricNext
                                    then

                                        local Back =
                                            CTX.MusicLyricBackNext

                                        local Front =
                                            CTX.MusicLyricNext

                                        Back.Text =
                                            Front.Text

                                        Back.Visible =
                                            Front.Visible

                                        Back.TextColor3 =
                                            Front.TextColor3

                                        Back.TextTransparency =
                                            Front.TextTransparency

                                        Back.TextStrokeTransparency =
                                            Front.TextStrokeTransparency
                                    end


                                    ------------------------------------------------
                                    -- 远层辉光
                                    ------------------------------------------------

                                    if
                                        CTX.MusicLyricBackGlowFar
                                        and
                                        CTX.MusicLyricGlowFar
                                    then

                                        local Back =
                                            CTX.MusicLyricBackGlowFar

                                        local Front =
                                            CTX.MusicLyricGlowFar

                                        Back.Text =
                                            Front.Text

                                        Back.TextColor3 =
                                            Front.TextColor3

                                        Back.TextTransparency =
                                            Front.TextTransparency

                                        Back.TextStrokeColor3 =
                                            Front.TextStrokeColor3

                                        Back.TextStrokeTransparency =
                                            Front.TextStrokeTransparency

                                        local BackScale =
                                            Back:
                                                FindFirstChildOfClass(
                                                    "UIScale"
                                                )

                                        local FrontScale =
                                            CTX.MusicLyricGlowFarScale

                                        if
                                            BackScale
                                            and
                                            FrontScale
                                        then

                                            BackScale.Scale =
                                                FrontScale.Scale
                                        end
                                    end


                                    ------------------------------------------------
                                    -- 近层辉光
                                    ------------------------------------------------

                                    if
                                        CTX.MusicLyricBackGlowNear
                                        and
                                        CTX.MusicLyricGlowNear
                                    then

                                        local Back =
                                            CTX.MusicLyricBackGlowNear

                                        local Front =
                                            CTX.MusicLyricGlowNear

                                        Back.Text =
                                            Front.Text

                                        Back.TextColor3 =
                                            Front.TextColor3

                                        Back.TextTransparency =
                                            Front.TextTransparency

                                        Back.TextStrokeColor3 =
                                            Front.TextStrokeColor3

                                        Back.TextStrokeTransparency =
                                            Front.TextStrokeTransparency

                                        local BackScale =
                                            Back:
                                                FindFirstChildOfClass(
                                                    "UIScale"
                                                )

                                        local FrontScale =
                                            CTX.MusicLyricGlowNearScale

                                        if
                                            BackScale
                                            and
                                            FrontScale
                                        then

                                            BackScale.Scale =
                                                FrontScale.Scale
                                        end
                                    end


                                    ------------------------------------------------
                                    -- 红色底部光条
                                    ------------------------------------------------

                                    if
                                        CTX.MusicLyricBackAccent
                                        and
                                        CTX.MusicLyricAccent
                                    then

                                        CTX.MusicLyricBackAccent.Size =
                                            CTX.MusicLyricAccent.Size

                                        CTX.MusicLyricBackAccent.BackgroundColor3 =
                                            CTX.MusicLyricAccent.BackgroundColor3

                                        CTX.MusicLyricBackAccent.BackgroundTransparency =
                                            CTX.MusicLyricAccent.BackgroundTransparency
                                    end


                                    ------------------------------------------------
                                    -- 整体歌词弹跳 / 大小
                                    ------------------------------------------------

                                    if
                                        CTX.MusicLyricBackScale
                                        and
                                        CTX.MusicLyricUIScale
                                    then

                                        CTX.MusicLyricBackScale.Scale =
                                            CTX.MusicLyricUIScale.Scale
                                    end


                                    ------------------------------------------------
                                    -- 上下漂浮
                                    ------------------------------------------------

                                    if
                                        CTX.MusicLyricBackRoot
                                        and
                                        CTX.MusicLyricRoot
                                    then

                                        CTX.MusicLyricBackRoot.Position =
                                            CTX.MusicLyricRoot.Position
                                    end
                                end

                            end
                        )
            end
        )

        print(
            "[CART3R] MUSIC V12 LUMA NETEASE ready"
        )
    end
)

--============================================================
--              CART3R OBSIDIAN CRIMSON
--                   V8 PART 4 / 4
--============================================================

--============================================================
-- PLAYER RUNTIME
--============================================================

CART3R_Module(
    "PLAYER RUNTIME",

    function()

        local LocalPlayer =
            CTX.LocalPlayer

        local UIS =
            CTX.UserInputService

        local RunService =
            CTX.RunService

        local Library =
            CTX.Library

        --------------------------------------------------------
        -- CHARACTER HELPERS
        --------------------------------------------------------

        CTX.GetCharacter =
            function()

                return
                    LocalPlayer.Character
            end

        CTX.GetHumanoid =
            function()

                local Character =
                    CTX.GetCharacter()

                if not Character then
                    return nil
                end

                return
                    Character:
                        FindFirstChildOfClass(
                            "Humanoid"
                        )
            end

        CTX.GetRootPart =
            function()

                local Character =
                    CTX.GetCharacter()

                if not Character then
                    return nil
                end

                return
                    Character:
                        FindFirstChild(
                            "HumanoidRootPart"
                        )
                    or
                    Character:
                        FindFirstChild(
                            "Torso"
                        )
                    or
                    Character:
                        FindFirstChild(
                            "UpperTorso"
                        )
            end

        --------------------------------------------------------
        -- ORIGINAL MOVEMENT
        --------------------------------------------------------

        CTX.MovementOriginal = {

            Humanoid =
                nil,

            WalkSpeed =
                nil,

            JumpPower =
                nil,

            JumpHeight =
                nil,

            UseJumpPower =
                nil,
        }

        --------------------------------------------------------
        -- CAPTURE ORIGINAL
        --------------------------------------------------------

        CTX.CaptureMovementOriginal =
            function()

                local Humanoid =
                    CTX.GetHumanoid()

                if not Humanoid then
                    return
                end

                if
                    CTX.MovementOriginal.Humanoid
                    ~=
                    Humanoid
                then

                    CTX.MovementOriginal.Humanoid =
                        Humanoid

                    CTX.MovementOriginal.WalkSpeed =
                        Humanoid.WalkSpeed

                    CTX.MovementOriginal.JumpPower =
                        Humanoid.JumpPower

                    CTX.MovementOriginal.JumpHeight =
                        Humanoid.JumpHeight

                    CTX.MovementOriginal.UseJumpPower =
                        Humanoid.UseJumpPower
                end
            end

        --------------------------------------------------------
        -- RESTORE MOVEMENT
        --------------------------------------------------------

        CTX.RestoreMovement =
            function()

                local Humanoid =
                    CTX.GetHumanoid()

                if not Humanoid then
                    return
                end

                if
                    CTX.MovementOriginal.Humanoid
                    ~=
                    Humanoid
                then

                    return
                end

                pcall(
                    function()

                        if
                            CTX.MovementOriginal.WalkSpeed
                            ~= nil
                        then

                            Humanoid.WalkSpeed =
                                CTX.MovementOriginal.WalkSpeed
                        end

                        if
                            CTX.MovementOriginal.UseJumpPower
                            ~= nil
                        then

                            Humanoid.UseJumpPower =
                                CTX.MovementOriginal.UseJumpPower
                        end

                        if
                            CTX.MovementOriginal.JumpPower
                            ~= nil
                        then

                            Humanoid.JumpPower =
                                CTX.MovementOriginal.JumpPower
                        end

                        if
                            CTX.MovementOriginal.JumpHeight
                            ~= nil
                        then

                            Humanoid.JumpHeight =
                                CTX.MovementOriginal.JumpHeight
                        end
                    end
                )
            end

        --------------------------------------------------------
        -- APPLY MOVEMENT
        --------------------------------------------------------

        CTX.ApplyMovementValues =
            function()

                local Humanoid =
                    CTX.GetHumanoid()

                if not Humanoid then
                    return
                end

                CTX.CaptureMovementOriginal()

                ------------------------------------------------
                -- PLAYER MODULE MASTER
                ------------------------------------------------

                local PlayerEnabled =
                    Library.Toggles.PlayerEnabled
                    and
                    Library.Toggles.PlayerEnabled.Value

                ------------------------------------------------
                -- WALKSPEED
                ------------------------------------------------

                if
                    PlayerEnabled
                    and
                    Library.Toggles.WalkSpeedEnabled
                    and
                    Library.Toggles.WalkSpeedEnabled.Value
                then

                    local Value =
                        tonumber(
                            Library.Options.WalkSpeedValue
                            and
                            Library.Options.WalkSpeedValue.Value
                        )
                        or
                        24

                    pcall(
                        function()

                            Humanoid.WalkSpeed =
                                Value
                        end
                    )
                    
                    end

                ------------------------------------------------
                -- JUMP
                ------------------------------------------------

                if
                    PlayerEnabled
                    and
                    Library.Toggles.JumpPowerEnabled
                    and
                    Library.Toggles.JumpPowerEnabled.Value
                then

                    local Value =
                        tonumber(
                            Library.Options.JumpPowerValue
                            and
                            Library.Options.JumpPowerValue.Value
                        )
                        or
                        60

                    pcall(
                        function()

                            Humanoid.UseJumpPower =
                                true

                            Humanoid.JumpPower =
                                Value
                        end
                    )
                end
            end


        --------------------------------------------------------
        -- INFINITE JUMP
        --------------------------------------------------------

        CTX.InfiniteJumpConnection =
            UIS.JumpRequest:
                Connect(
                    function()

                        if
                            CTX.Unloaded
                            or
                            not Library.Toggles.PlayerEnabled
                            or
                            not Library.Toggles.PlayerEnabled.Value
                            or
                            not Library.Toggles.InfiniteJump
                            or
                            not Library.Toggles.InfiniteJump.Value
                        then

                            return
                        end

                        local Humanoid =
                            CTX.GetHumanoid()

                        if Humanoid then

                            pcall(
                                function()

                                    Humanoid:
                                        ChangeState(
                                            Enum.HumanoidStateType.Jumping
                                        )
                                end
                            )
                        end
                    end
                )

        --------------------------------------------------------
        -- NOCLIP ORIGINAL STATE
        --------------------------------------------------------

        CTX.NoClipOriginal =
            setmetatable(
                {},
                {
                    __mode = "k",
                }
            )

        --------------------------------------------------------
        -- APPLY NOCLIP
        --------------------------------------------------------

        CTX.ApplyNoClip =
            function()

                local Character =
                    CTX.GetCharacter()

                if not Character then
                    return
                end

                for _,
                    Object
                in ipairs(
                    Character:GetDescendants()
                ) do

                    if
                        Object:IsA(
                            "BasePart"
                        )
                    then

                        if
                            CTX.NoClipOriginal[
                                Object
                            ]
                            ==
                            nil
                        then

                            CTX.NoClipOriginal[
                                Object
                            ] =
                                Object.CanCollide
                        end

                        Object.CanCollide =
                            false
                    end
                end
            end

        --------------------------------------------------------
        -- RESTORE NOCLIP
        --------------------------------------------------------

        CTX.RestoreNoClip =
            function()

                for Part,
                    Original
                in pairs(
                    CTX.NoClipOriginal
                ) do

                    if
                        Part
                        and
                        Part.Parent
                    then

                        pcall(
                            function()

                                Part.CanCollide =
                                    Original
                            end
                        )
                    end

                    CTX.NoClipOriginal[
                        Part
                    ] =
                        nil
                end
            end

        --------------------------------------------------------
        -- PLAYER LOOP
        --------------------------------------------------------

        CTX.PlayerRuntimeConnection =
            RunService.Stepped:
                Connect(
                    function()

                        if CTX.Unloaded then
                            return
                        end

                        pcall(
                            CTX.ApplyMovementValues
                        )

                        local PlayerEnabled =
                            Library.Toggles.PlayerEnabled
                            and
                            Library.Toggles.PlayerEnabled.Value

                        if
                            PlayerEnabled
                            and
                            Library.Toggles.NoClip
                            and
                            Library.Toggles.NoClip.Value
                        then

                            CTX.ApplyNoClip()

                        else

                            CTX.RestoreNoClip()
                        end
                    end
                )

        --------------------------------------------------------
        -- PLAYER MASTER TOGGLE
        --------------------------------------------------------

        if
            Library.Toggles.PlayerEnabled
        then

            Library.Toggles.PlayerEnabled:
                OnChanged(
                    function()

                        if
                            not Library.Toggles.PlayerEnabled.Value
                        then

                            CTX.RestoreNoClip()

                            CTX.RestoreMovement()
                        end
                    end
                )
        end

        --------------------------------------------------------
        -- NOCLIP TOGGLE RESTORE
        --------------------------------------------------------

        if
            Library.Toggles.NoClip
        then

            Library.Toggles.NoClip:
                OnChanged(
                    function()

                        if
                            not Library.Toggles.NoClip.Value
                        then

                            CTX.RestoreNoClip()
                        end
                    end
                )
        end

        --------------------------------------------------------
        -- MOVEMENT TOGGLE RESTORE
        --------------------------------------------------------

        if
            Library.Toggles.WalkSpeedEnabled
        then

            Library.Toggles.WalkSpeedEnabled:
                OnChanged(
                    function()

                        pcall(
                            CTX.ApplyMovementValues
                        )
                    end
                )
        end

        if
            Library.Toggles.JumpPowerEnabled
        then

            Library.Toggles.JumpPowerEnabled:
                OnChanged(
                    function()

                        pcall(
                            CTX.ApplyMovementValues
                        )
                    end
                )
        end

        --------------------------------------------------------
        -- RESPAWN
        --------------------------------------------------------

        CTX.CharacterAddedConnection =
            LocalPlayer.CharacterAdded:
                Connect(
                    function()

                        task.wait(
                            0.6
                        )

                        CTX.NoClipOriginal =
                            setmetatable(
                                {},
                                {
                                    __mode = "k",
                                }
                            )

                        CTX.MovementOriginal = {

                            Humanoid =
                                nil,

                            WalkSpeed =
                                nil,

                            JumpPower =
                                nil,

                            JumpHeight =
                                nil,

                            UseJumpPower =
                                nil,
                        }

                        CTX.CaptureMovementOriginal()

                        CTX.ApplyMovementValues()
                    end
                )

        CTX.CaptureMovementOriginal()

        print(
            "[CART3R] Player runtime ready"
        )
    end
)

--============================================================
-- PLAYER HIGHLIGHT
--============================================================

CART3R_Module(
    "PLAYER HIGHLIGHT",

    function()

        local Players =
            CTX.Players

        local LocalPlayer =
            CTX.LocalPlayer

        local Library =
            CTX.Library

        CTX.PlayerHighlights =
            {}

        --------------------------------------------------------
        -- GET SELECTED PLAYER
        --------------------------------------------------------

        CTX.GetSelectedPlayer =
            function()

                local Option =
                    Library.Options.PlayerTarget

                if not Option then
                    return nil
                end

                local Value =
                    Option.Value

                if
                    not Value
                    or
                    Value
                    ==
                    "所有人"
                then

                    return nil
                end

                return
                    Players:
                        FindFirstChild(
                            tostring(
                                Value
                            )
                        )
            end

        --------------------------------------------------------
        -- REMOVE HIGHLIGHT
        --------------------------------------------------------

        CTX.RemovePlayerHighlight =
            function(
                Player
            )

                local Highlight =
                    CTX.PlayerHighlights[
                        Player
                    ]

                if Highlight then

                    pcall(
                        function()

                            Highlight:
                                Destroy()
                        end
                    )

                    CTX.PlayerHighlights[
                        Player
                    ] =
                        nil
                end
            end

        --------------------------------------------------------
        -- UPDATE
        --------------------------------------------------------

        CTX.UpdatePlayerHighlights =
            function()

                local PlayerMaster =
                    Library.Toggles.PlayerEnabled
                    and
                    Library.Toggles.PlayerEnabled.Value

                local Enabled =
                    PlayerMaster
                    and
                    Library.Toggles.PlayerHighlight
                    and
                    Library.Toggles.PlayerHighlight.Value

                local SelectedName =
                    Library.Options.PlayerTarget
                    and
                    Library.Options.PlayerTarget.Value
                    or
                    "所有人"

                if not Enabled then

                    for Player
                    in pairs(
                        CTX.PlayerHighlights
                    ) do

                        CTX.RemovePlayerHighlight(
                            Player
                        )
                    end

                    return
                end

                for _,
                    Player
                in ipairs(
                    Players:GetPlayers()
                ) do

                    if
                        Player
                        ~=
                        LocalPlayer
                    then

                        local ShouldShow =
                            SelectedName
                            ==
                            "所有人"
                            or
                            Player.Name
                            ==
                            SelectedName

                        if ShouldShow then

                            local Character =
                                Player.Character

                            if Character then

                                local Highlight =
                                    CTX.PlayerHighlights[
                                        Player
                                    ]

                                if
                                    not Highlight
                                    or
                                    not Highlight.Parent
                                then

                                    Highlight =
                                        Instance.new(
                                            "Highlight"
                                        )

                                    Highlight.Name =
                                        "CART3R_PlayerHighlight"

                                    Highlight.DepthMode =
                                        Enum.HighlightDepthMode.AlwaysOnTop

                                    Highlight.FillColor =
                                        CTX.C.Accent

                                    Highlight.OutlineColor =
                                        CTX.C.AccentBright

                                    Highlight.FillTransparency =
                                        0.78

                                    Highlight.OutlineTransparency =
                                        0

                                    Highlight.Adornee =
                                        Character

                                    Highlight.Parent =
                                        Character

                                    CTX.PlayerHighlights[
                                        Player
                                    ] =
                                        Highlight
                                end
                            end

                        else

                            CTX.RemovePlayerHighlight(
                                Player
                            )
                        end
                    end
                end
            end

        --------------------------------------------------------
        -- PLAYER INFO
        --------------------------------------------------------

        CTX.PlayerInfoBillboards =
            {}

        CTX.RemovePlayerInfo =
            function(
                Player
            )

                local Billboard =
                    CTX.PlayerInfoBillboards[
                        Player
                    ]

                if Billboard then

                    pcall(
                        function()

                            Billboard:
                                Destroy()
                        end
                    )

                    CTX.PlayerInfoBillboards[
                        Player
                    ] =
                        nil
                end
            end

        CTX.UpdatePlayerInfo =
            function()

                local PlayerMaster =
                    Library.Toggles.PlayerEnabled
                    and
                    Library.Toggles.PlayerEnabled.Value

                local Enabled =
                    PlayerMaster
                    and
                    Library.Toggles.PlayerInfo
                    and
                    Library.Toggles.PlayerInfo.Value

                local SelectedName =
                    Library.Options.PlayerTarget
                    and
                    Library.Options.PlayerTarget.Value
                    or
                    "所有人"

                if not Enabled then

                    for Player
                    in pairs(
                        CTX.PlayerInfoBillboards
                    ) do

                        CTX.RemovePlayerInfo(
                            Player
                        )
                    end

                    return
                end

                local LocalRoot =
                    CTX.GetRootPart()

                for _,
                    Player
                in ipairs(
                    Players:GetPlayers()
                ) do

                    if Player ~= LocalPlayer then

                        local ShouldShow =
                            SelectedName
                            ==
                            "所有人"
                            or
                            Player.Name
                            ==
                            SelectedName

                        local Character =
                            Player.Character

                        local Head =
                            Character
                            and
                            Character:
                                FindFirstChild(
                                    "Head"
                                )

                        local Humanoid =
                            Character
                            and
                            Character:
                                FindFirstChildOfClass(
                                    "Humanoid"
                                )

                        local Root =
                            Character
                            and
                            (
                                Character:
                                    FindFirstChild(
                                        "HumanoidRootPart"
                                    )
                                or
                                Character:
                                    FindFirstChild(
                                        "Torso"
                                    )
                            )

                        if
                            ShouldShow
                            and
                            Head
                            and
                            Humanoid
                            and
                            Humanoid.Health > 0
                        then

                            local Billboard =
                                CTX.PlayerInfoBillboards[
                                    Player
                                ]

                            if
                                not Billboard
                                or
                                not Billboard.Parent
                            then

                                Billboard =
                                    Instance.new(
                                        "BillboardGui"
                                    )

                                Billboard.Name =
                                    "CART3R_PlayerInfo"

                                Billboard.Size =
                                    UDim2.fromOffset(
                                        220,
                                        70
                                    )

                                Billboard.StudsOffset =
                                    Vector3.new(
                                        0,
                                        3.7,
                                        0
                                    )

                                Billboard.AlwaysOnTop =
                                    true

                                Billboard.LightInfluence =
                                    0

                                Billboard.Adornee =
                                    Head

                                Billboard.Parent =
                                    Head

                                local Label =
                                    Instance.new(
                                        "TextLabel"
                                    )

                                Label.Name =
                                    "Info"

                                Label.Size =
                                    UDim2.fromScale(
                                        1,
                                        1
                                    )

                                Label.BackgroundTransparency =
                                    1

                                Label.Font =
                                    Enum.Font.GothamSemibold

                                Label.TextSize =
                                    12

                                Label.TextWrapped =
                                    true

                                Label.TextColor3 =
                                    CTX.C.AccentBright

                                Label.TextStrokeColor3 =
                                    Color3.new(
                                        0,
                                        0,
                                        0
                                    )

                                Label.TextStrokeTransparency =
                                    0.25

                                Label.Parent =
                                    Billboard

                                CTX.PlayerInfoBillboards[
                                    Player
                                ] =
                                    Billboard
                            end

                            local Label =
                                Billboard:
                                    FindFirstChild(
                                        "Info"
                                    )

                            if Label then

                                local Distance =
                                    "--"

                                if
                                    LocalRoot
                                    and
                                    Root
                                then

                                    Distance =
                                        tostring(
                                            math.floor(
                                                (
                                                    Root.Position
                                                    -
                                                    LocalRoot.Position
                                                ).Magnitude
                                            )
                                        )
                                end

                                Label.Text =
                                    Player.DisplayName
                                    ..
                                    " (@"
                                    ..
                                    Player.Name
                                    ..
                                    ")\nHP "
                                    ..
                                    tostring(
                                        math.floor(
                                            Humanoid.Health
                                        )
                                    )
                                    ..
                                    "/"
                                    ..
                                    tostring(
                                        math.floor(
                                            Humanoid.MaxHealth
                                        )
                                    )
                                    ..
                                    "  • "
                                    ..
                                    Distance
                                    ..
                                    " studs"
                            end

                        else

                            CTX.RemovePlayerInfo(
                                Player
                            )
                        end
                    end
                end
            end

        --------------------------------------------------------
        -- PLAYER EVENTS
        --------------------------------------------------------

        CTX.PlayerAddedConnection =
            Players.PlayerAdded:
                Connect(
                    function()

                        task.wait(
                            0.2
                        )

                        if
                            CTX.RefreshPlayerTargetList
                        then

                            CTX.RefreshPlayerTargetList()
                        end
                    end
                )

        CTX.PlayerRemovingConnection =
            Players.PlayerRemoving:
                Connect(
                    function(
                        Player
                    )

                        CTX.RemovePlayerHighlight(
                            Player
                        )

                        CTX.RemovePlayerInfo(
                            Player
                        )

                        task.defer(
                            function()

                                if
                                    CTX.RefreshPlayerTargetList
                                then

                                    CTX.RefreshPlayerTargetList()
                                end
                            end
                        )
                    end
                )

        --------------------------------------------------------
        -- LOOP
        --------------------------------------------------------

        task.spawn(
            function()

                while
                    not CTX.Unloaded
                    and
                    not Library.Unloaded
                do

                    pcall(
                        CTX.UpdatePlayerHighlights
                    )

                    pcall(
                        CTX.UpdatePlayerInfo
                    )

                    task.wait(
                        0.3
                    )
                end
            end
        )

        print(
            "[CART3R] Player highlight/info ready"
        )
    end
)

--============================================================
-- ESP SYSTEM
--============================================================

CART3R_Module(
    "ESP SYSTEM",

    function()

        local Players =
            CTX.Players

        local LocalPlayer =
            CTX.LocalPlayer

        local RunService =
            CTX.RunService

        local Library =
            CTX.Library

        CTX.ESPObjects =
            {}

        --------------------------------------------------------
        -- REMOVE
        --------------------------------------------------------

        CTX.RemoveESP =
            function(
                Player
            )

                local Data =
                    CTX.ESPObjects[
                        Player
                    ]

                if not Data then
                    return
                end

                if Data.Highlight then

                    pcall(
                        function()

                            Data.Highlight:
                                Destroy()
                        end
                    )
                end

                if Data.Billboard then

                    pcall(
                        function()

                            Data.Billboard:
                                Destroy()
                        end
                    )
                end

                CTX.ESPObjects[
                    Player
                ] =
                    nil
            end

        --------------------------------------------------------
        -- CREATE
        --------------------------------------------------------

        CTX.CreateESP =
            function(
                Player
            )

                if
                    Player
                    ==
                    LocalPlayer
                then

                    return nil
                end

                local Character =
                    Player.Character

                if not Character then
                    return nil
                end

                local Head =
                    Character:
                        FindFirstChild(
                            "Head"
                        )

                local Humanoid =
                    Character:
                        FindFirstChildOfClass(
                            "Humanoid"
                        )

                if
                    not Head
                    or
                    not Humanoid
                then

                    return nil
                end

                local Highlight =
                    Instance.new(
                        "Highlight"
                    )

                Highlight.Name =
                    "CART3R_ESP"

                Highlight.DepthMode =
                    Enum.HighlightDepthMode.AlwaysOnTop

                Highlight.Adornee =
                    Character

                Highlight.Parent =
                    Character

                local Billboard =
                    Instance.new(
                        "BillboardGui"
                    )

                Billboard.Name =
                    "CART3R_ESP_Info"

                Billboard.Size =
                    UDim2.fromOffset(
                        240,
                        60
                    )

                Billboard.StudsOffset =
                    Vector3.new(
                        0,
                        2.7,
                        0
                    )

                Billboard.AlwaysOnTop =
                    true

                Billboard.LightInfluence =
                    0

                Billboard.Adornee =
                    Head

                Billboard.Parent =
                    Head

                local Label =
                    Instance.new(
                        "TextLabel"
                    )

                Label.Name =
                    "Info"

                Label.BackgroundTransparency =
                    1

                Label.Size =
                    UDim2.fromScale(
                        1,
                        1
                    )

                Label.Font =
                    Enum.Font.GothamSemibold

                Label.TextSize =
                    13

                Label.TextColor3 =
                    CTX.C.Font

                Label.TextStrokeColor3 =
                    Color3.new(
                        0,
                        0,
                        0
                    )

                Label.TextStrokeTransparency =
                    0.3

                Label.TextWrapped =
                    true

                Label.Parent =
                    Billboard

                local Data = {

                    Highlight =
                        Highlight,

                    Billboard =
                        Billboard,

                    Label =
                        Label,

                    Character =
                        Character,

                    Humanoid =
                        Humanoid,

                    Head =
                        Head,
                }

                CTX.ESPObjects[
                    Player
                ] =
                    Data

                return Data
            end

        --------------------------------------------------------
        -- TEAM CHECK
        --------------------------------------------------------

        CTX.IsSameTeam =
            function(
                Player
            )

                if
                    not Player
                    or
                    not LocalPlayer
                then

                    return false
                end

                if
                    not Player.Team
                    or
                    not LocalPlayer.Team
                then

                    return false
                end

                return
                    Player.Team
                    ==
                    LocalPlayer.Team
            end

        --------------------------------------------------------
        -- SHOULD SHOW
        --------------------------------------------------------

        CTX.ShouldShowESP =
            function(
                Player
            )

                if
                    not Library.Toggles.VisualMaster
                    or
                    not Library.Toggles.VisualMaster.Value
                then

                    return false
                end

                if
                    Library.Toggles.VisualTeamCheck
                    and
                    Library.Toggles.VisualTeamCheck.Value
                    and
                    CTX.IsSameTeam(
                        Player
                    )
                then

                    return false
                end

                local TargetMode =
                    Library.Options.VisualTargetMode
                    and
                    Library.Options.VisualTargetMode.Value
                    or
                    "全部玩家"

                if
                    TargetMode
                    ==
                    "玩家页选中目标"
                then

                    local Selected =
                        Library.Options.PlayerTarget
                        and
                        Library.Options.PlayerTarget.Value

                    if
                        Selected
                        and
                        Selected ~= "所有人"
                        and
                        Player.Name
                        ~= Selected
                    then

                        return false
                    end
                end

                return true
            end

--------------------------------------------------------
        -- TEAM COLOR
        --------------------------------------------------------

        CTX.GetESPTeamColor =
            function(Player, Fallback)

                local UseTeamColor =
                    Library.Toggles.VisualUseTeamColors
                    and
                    Library.Toggles.VisualUseTeamColors.Value

                if not UseTeamColor then
                    return Fallback
                end

                local Team = Player and Player.Team

                if Team then

                    local Success, TeamColor =
                        pcall(
                            function()

                                return Team.TeamColor.Color

                            end
                        )

                    if
                        Success
                        and
                        typeof(TeamColor) == "Color3"
                    then

                        return TeamColor
                    end
                end

                local Success, PlayerTeamColor =
                    pcall(
                        function()

                            return Player.TeamColor.Color

                        end
                    )

                if
                    Success
                    and
                    typeof(PlayerTeamColor) == "Color3"
                then

                    return PlayerTeamColor
                end

                return Fallback
            end

        --------------------------------------------------------
        -- UPDATE
        --------------------------------------------------------

        CTX.UpdateESP =
            function()

                local LocalRoot =
                    CTX.GetRootPart()

                local Accent =
                    CTX.C.AccentBright

                local Fill =
                    CTX.C.Accent

                if
                    Library.Options.VisualAccentColor
                    and
                    Library.Options.VisualAccentColor.Value
                then

                    Accent =
                        Library.Options.VisualAccentColor.Value
                end

                if
                    Library.Options.VisualFillColor
                    and
                    Library.Options.VisualFillColor.Value
                then

                    Fill =
                        Library.Options.VisualFillColor.Value
                end

                local FillTransparency =
                    (
                        tonumber(
                            Library.Options.VisualFillTransparency
                            and
                            Library.Options.VisualFillTransparency.Value
                        )
                        or
                        82
                    )
                    /
                    100

                local OutlineTransparency =
                    (
                        tonumber(
                            Library.Options.VisualOutlineTransparency
                            and
                            Library.Options.VisualOutlineTransparency.Value
                        )
                        or
                        0
                    )
                    /
                    100

                local MaxDistance =
                    tonumber(
                        Library.Options.VisualDistanceLimit
                        and
                        Library.Options.VisualDistanceLimit.Value
                    )
                    or
                    1500

                for _,
                    Player
                in ipairs(
                    Players:GetPlayers()
                ) do

                    if Player ~= LocalPlayer then

                        local Character =
                            Player.Character

                        local Humanoid =
                            Character
                            and
                            Character:
                                FindFirstChildOfClass(
                                    "Humanoid"
                                )

                        local Root =
                            Character
                            and
                            (
                                Character:
                                    FindFirstChild(
                                        "HumanoidRootPart"
                                    )
                                or
                                Character:
                                    FindFirstChild(
                                        "Torso"
                                    )
                                or
                                Character:
                                    FindFirstChild(
                                        "UpperTorso"
                                    )
                            )

                        if
                            not Character
                            or
                            not Humanoid
                            or
                            not Root
                            or
                            Humanoid.Health <= 0
                            or
                            not CTX.ShouldShowESP(
                                Player
                            )
                        then

                            CTX.RemoveESP(
                                Player
                            )

                        else

                            local Distance =
                                math.huge

                            if LocalRoot then

                                Distance =
                                    (
                                        Root.Position
                                        -
                                        LocalRoot.Position
                                    ).Magnitude
                            end

                            if
                                Distance
                                >
                                MaxDistance
                            then

                                CTX.RemoveESP(
                                    Player
                                )

                            else

                                local Data =
                                    CTX.ESPObjects[
                                        Player
                                    ]

                                if
                                    not Data
                                    or
                                    Data.Character
                                    ~=
                                    Character
                                then

                                    CTX.RemoveESP(
                                        Player
                                    )

                                    Data =
                                        CTX.CreateESP(
                                            Player
                                        )
                                end

                                if Data then

                                    if Data.Highlight then

                                        Data.Highlight.Enabled =
                                            Library.Toggles.VisualHighlight
                                            and
                                            Library.Toggles.VisualHighlight.Value
                                            or
                                            false

                                        local TeamAccent =
                                            CTX.GetESPTeamColor(
                                                Player,
                                                Accent
                                            )

                                        local TeamFill =
                                            Library.Toggles.VisualUseTeamColors
                                            and
                                            Library.Toggles.VisualUseTeamColors.Value
                                            and
                                            TeamAccent:Lerp(
                                                Color3.new(0, 0, 0),
                                                0.28
                                            )
                                            or
                                            Fill

                                        Data.Highlight.FillColor =
                                            TeamFill

                                        Data.Highlight.OutlineColor =
                                            TeamAccent

                                        Data.Highlight.FillTransparency =
                                            FillTransparency

                                        Data.Highlight.OutlineTransparency =
                                            OutlineTransparency
                                    end

                                    if Data.Label then

                                        local ESPTextColor =
                                            CTX.GetESPTeamColor(
                                                Player,
                                                Accent
                                            )

                                        Data.Label.TextColor3 =
                                            ESPTextColor

                                        local Lines =
                                            {}

                                        if
                                            Library.Toggles.VisualNames
                                            and
                                            Library.Toggles.VisualNames.Value
                                        then

                                            Lines[
                                                #Lines + 1
                                            ] =
                                                Player.DisplayName
                                                ..
                                                " (@"
                                                ..
                                                Player.Name
                                                ..
                                                ")"
                                        end

                                        if
                                            Library.Toggles.VisualHealth
                                            and
                                            Library.Toggles.VisualHealth.Value
                                        then

                                            Lines[
                                                #Lines + 1
                                            ] =
                                                "HP "
                                                ..
                                                tostring(
                                                    math.floor(
                                                        Humanoid.Health
                                                    )
                                                )
                                                ..
                                                " / "
                                                ..
                                                tostring(
                                                    math.floor(
                                                        Humanoid.MaxHealth
                                                    )
                                                )
                                        end

                                        if
                                            Library.Toggles.VisualDistance
                                            and
                                            Library.Toggles.VisualDistance.Value
                                        then

                                            Lines[
                                                #Lines + 1
                                            ] =
                                                tostring(
                                                    math.floor(
                                                        Distance
                                                    )
                                                )
                                                ..
                                                " studs"
                                        end

                                        Data.Label.Text =
                                            table.concat(
                                                Lines,
                                                "\n"
                                            )

                                        Data.Label.TextColor3 =
                                            Accent

                                        Data.Billboard.Enabled =
                                            #Lines > 0
                                    end
                                end
                            end
                        end
                    end
                end
            end

        --------------------------------------------------------
        -- LOOP
        --------------------------------------------------------

        CTX.ESPConnection =
            RunService.RenderStepped:
                Connect(
                    function()

                        if CTX.Unloaded then
                            return
                        end

                        pcall(
                            CTX.UpdateESP
                        )
                    end
                )

        print(
            "[CART3R] ESP ready"
        )
    end
)

--============================================================
-- AIM SYSTEM V8
--============================================================

CART3R_Module(
    "AIM SYSTEM",

    function()

        local Players =
            CTX.Players

        local LocalPlayer =
            CTX.LocalPlayer

        local UIS =
            CTX.UserInputService

        local RunService =
            CTX.RunService

        local Library =
            CTX.Library

        CTX.AimCurrentTarget =
            nil

        CTX.AimMouse2Down =
            false

        CTX.AimMouse1Down =
            false

        --------------------------------------------------------
        -- INPUT
        --------------------------------------------------------

        CTX.AimInputBegan =
            UIS.InputBegan:
                Connect(
                    function(
                        Input,
                        Processed
                    )

                        if Processed then
                            return
                        end

                        if
                            Input.UserInputType
                            ==
                            Enum.UserInputType.MouseButton2
                        then

                            CTX.AimMouse2Down =
                                true
                        end

                        if
                            Input.UserInputType
                            ==
                            Enum.UserInputType.MouseButton1
                        then

                            CTX.AimMouse1Down =
                                true
                        end
                    end
                )

        CTX.AimInputEnded =
            UIS.InputEnded:
                Connect(
                    function(
                        Input
                    )

                        if
                            Input.UserInputType
                            ==
                            Enum.UserInputType.MouseButton2
                        then

                            CTX.AimMouse2Down =
                                false
                        end

                        if
                            Input.UserInputType
                            ==
                            Enum.UserInputType.MouseButton1
                        then

                            CTX.AimMouse1Down =
                                false
                        end
                    end
                )

        --------------------------------------------------------
        -- ACTIVATION
        --------------------------------------------------------

        CTX.IsAimActivationActive =
            function()

                local Mode =
                    Library.Options.AimActivation
                    and
                    Library.Options.AimActivation.Value
                    or
                    "始终"

                if Mode == "始终" then
                    return true
                end

                if Mode == "按住右键" then
                    return CTX.AimMouse2Down
                end

                if Mode == "按住左键" then
                    return CTX.AimMouse1Down
                end

                return true
            end

        --------------------------------------------------------
        -- TARGET PART
        --------------------------------------------------------

        CTX.GetAimTargetPart =
            function(
                Character
            )

                if not Character then
                    return nil
                end

                local Mode =
                    Library.Options.AimHitbox
                    and
                    Library.Options.AimHitbox.Value
                    or
                    "头部"

                if Mode == "头部" then

                    return
                        Character:
                            FindFirstChild(
                                "Head"
                            )
                end

                if Mode == "胸部" then

                    return
                        Character:
                            FindFirstChild(
                                "UpperTorso"
                            )
                        or
                        Character:
                            FindFirstChild(
                                "Torso"
                            )
                        or
                        Character:
                            FindFirstChild(
                                "HumanoidRootPart"
                            )
                end

                if Mode == "根部" then

                    return
                        Character:
                            FindFirstChild(
                                "HumanoidRootPart"
                            )
                        or
                        Character:
                            FindFirstChild(
                                "Torso"
                            )
                end

                ------------------------------------------------
                -- NEAREST BODY PART
                ------------------------------------------------

                local Camera =
                    workspace.CurrentCamera

                if not Camera then
                    return nil
                end

                local Center =
                    Vector2.new(
                        Camera.ViewportSize.X / 2,
                        Camera.ViewportSize.Y / 2
                    )

                local Best =
                    nil

                local BestDistance =
                    math.huge

                local Names = {
                    "Head",
                    "UpperTorso",
                    "Torso",
                    "HumanoidRootPart",
                    "LowerTorso",
                }

                for _,
                    Name
                in ipairs(
                    Names
                ) do

                    local Part =
                        Character:
                            FindFirstChild(
                                Name
                            )

                    if
                        Part
                        and
                        Part:IsA(
                            "BasePart"
                        )
                    then

                        local Screen,
                            Visible =
                            Camera:
                                WorldToViewportPoint(
                                    Part.Position
                                )

                        if
                            Visible
                            and
                            Screen.Z > 0
                        then

                            local Distance =
                                (
                                    Vector2.new(
                                        Screen.X,
                                        Screen.Y
                                    )
                                    -
                                    Center
                                ).Magnitude

                            if
                                Distance
                                <
                                BestDistance
                            then

                                BestDistance =
                                    Distance

                                Best =
                                    Part
                            end
                        end
                    end
                end

                return Best
            end

        --------------------------------------------------------
        -- VISIBILITY
        --------------------------------------------------------

        CTX.IsAimVisible =
            function(
                TargetPart,
                Character
            )

                if
                    not Library.Toggles.AimVisibility
                    or
                    not Library.Toggles.AimVisibility.Value
                then

                    return true
                end

                local Camera =
                    workspace.CurrentCamera

                if
                    not Camera
                    or
                    not TargetPart
                then

                    return false
                end

                local Origin =
                    Camera.CFrame.Position

                local Direction =
                    TargetPart.Position
                    -
                    Origin

                local Params =
                    RaycastParams.new()

                Params.FilterType =
                    Enum.RaycastFilterType.Exclude

                local Filter = {}

                if LocalPlayer.Character then

                    Filter[
                        #Filter + 1
                    ] =
                        LocalPlayer.Character
                end

                Params.FilterDescendantsInstances =
                    Filter

                Params.IgnoreWater =
                    true

                local Result =
                    workspace:
                        Raycast(
                            Origin,
                            Direction,
                            Params
                        )

                if not Result then

                    return true
                end

                return
                    Result.Instance
                    and
                    Result.Instance:
                        IsDescendantOf(
                            Character
                        )
            end

        --------------------------------------------------------
        -- VALID TARGET
        --------------------------------------------------------

        CTX.IsAimTargetValid =
            function(
                Player,
                MaxDistance,
                FOV
            )

                if
                    not Player
                    or
                    Player == LocalPlayer
                then

                    return false
                end

                if
                    Library.Toggles.AimTeamCheck
                    and
                    Library.Toggles.AimTeamCheck.Value
                    and
                    CTX.IsSameTeam(
                        Player
                    )
                then

                    return false
                end

                local Character =
                    Player.Character

                if not Character then
                    return false
                end

                local Humanoid =
                    Character:
                        FindFirstChildOfClass(
                            "Humanoid"
                        )

                local Root =
                    Character:
                        FindFirstChild(
                            "HumanoidRootPart"
                        )
                    or
                    Character:
                        FindFirstChild(
                            "Torso"
                        )

                if
                    not Humanoid
                    or
                    Humanoid.Health <= 0
                    or
                    not Root
                then

                    return false
                end

                local LocalRoot =
                    CTX.GetRootPart()

                if
                    LocalRoot
                    and
                    (
                        Root.Position
                        -
                        LocalRoot.Position
                    ).Magnitude
                    >
                    MaxDistance
                then

                    return false
                end

                local TargetPart =
                    CTX.GetAimTargetPart(
                        Character
                    )

                if not TargetPart then
                    return false
                end

                local Camera =
                    workspace.CurrentCamera

                if not Camera then
                    return false
                end

                local Screen,
                    Visible =
                    Camera:
                        WorldToViewportPoint(
                            TargetPart.Position
                        )

                if
                    not Visible
                    or
                    Screen.Z <= 0
                then

                    return false
                end

                local Center =
                    Vector2.new(
                        Camera.ViewportSize.X / 2,
                        Camera.ViewportSize.Y / 2
                    )

                local ScreenDistance =
                    (
                        Vector2.new(
                            Screen.X,
                            Screen.Y
                        )
                        -
                        Center
                    ).Magnitude

                if
                    ScreenDistance
                    >
                    FOV
                then

                    return false
                end

                if
                    not CTX.IsAimVisible(
                        TargetPart,
                        Character
                    )
                then

                    return false
                end

                return
                    true,
                    TargetPart,
                    ScreenDistance,
                    Humanoid,
                    Root
            end

        --------------------------------------------------------
        -- FIND TARGET
        --------------------------------------------------------

        CTX.FindAimTarget =
            function()

                local Camera =
                    workspace.CurrentCamera

                if not Camera then
                    return nil
                end

                local FOV =
                    tonumber(
                        Library.Options.AimFOV
                        and
                        Library.Options.AimFOV.Value
                    )
                    or
                    180

                local MaxDistance =
                    tonumber(
                        Library.Options.AimMaxDistance
                        and
                        Library.Options.AimMaxDistance.Value
                    )
                    or
                    1500

                local Priority =
                    Library.Options.AimPriority
                    and
                    Library.Options.AimPriority.Value
                    or
                    "准星"

                ------------------------------------------------
                -- STICKY
                ------------------------------------------------

                if
                    Library.Toggles.AimSticky
                    and
                    Library.Toggles.AimSticky.Value
                    and
                    CTX.AimCurrentTarget
                then

                    local Valid,
                        TargetPart =
                        CTX.IsAimTargetValid(
                            CTX.AimCurrentTarget,
                            MaxDistance,
                            FOV
                        )

                    if Valid then

                        return
                            CTX.AimCurrentTarget,
                            TargetPart
                    end
                end

                local BestPlayer =
                    nil

                local BestPart =
                    nil

                local BestMetric =
                    math.huge

                local LocalRoot =
                    CTX.GetRootPart()

                for _,
                    Player
                in ipairs(
                    Players:GetPlayers()
                ) do

                    local Valid,
                        Part,
                        ScreenDistance,
                        Humanoid,
                        Root =
                        CTX.IsAimTargetValid(
                            Player,
                            MaxDistance,
                            FOV
                        )

                    if Valid then

                        local Metric =
                            ScreenDistance

                        if Priority == "距离" then

                            Metric =
                                LocalRoot
                                and
                                (
                                    Root.Position
                                    -
                                    LocalRoot.Position
                                ).Magnitude
                                or
                                math.huge

                        elseif Priority == "生命" then

                            Metric =
                                Humanoid.Health
                        end

                        if
                            Metric
                            <
                            BestMetric
                        then

                            BestMetric =
                                Metric

                            BestPlayer =
                                Player

                            BestPart =
                                Part
                        end
                    end
                end

                return
                    BestPlayer,
                    BestPart
            end

        --------------------------------------------------------
        -- PREDICTION
        --------------------------------------------------------

        CTX.GetPredictedAimPosition =
            function(
                Part
            )

                local Position =
                    Part.Position

                if
                    Library.Toggles.AimPrediction
                    and
                    Library.Toggles.AimPrediction.Value
                then

                    local Prediction =
                        (
                            tonumber(
                                Library.Options.AimPredictionTime
                                and
                                Library.Options.AimPredictionTime.Value
                            )
                            or
                            10
                        )
                        /
                        100

                    Position +=
                        Part.AssemblyLinearVelocity
                        *
                        Prediction
                end

                return Position
            end

        --------------------------------------------------------
        -- APPLY AIM
        --------------------------------------------------------

        CTX.ApplyAim =
            function(
                TargetPart
            )

                local Camera =
                    workspace.CurrentCamera

                if
                    not Camera
                    or
                    not TargetPart
                then

                    return
                end

                local Position =
                    CTX.GetPredictedAimPosition(
                        TargetPart
                    )

                local Desired =
                    CFrame.lookAt(
                        Camera.CFrame.Position,
                        Position
                    )

                if
                    Library.Toggles.AimInstant
                    and
                    Library.Toggles.AimInstant.Value
                then

                    Camera.CFrame =
                        Desired

                    return
                end

                local Smooth =
                    tonumber(
                        Library.Options.AimSmooth
                        and
                        Library.Options.AimSmooth.Value
                    )
                    or
                    18

                local Alpha =
                    math.clamp(
                        Smooth / 60,
                        0.02,
                        1
                    )

                Camera.CFrame =
                    Camera.CFrame:
                        Lerp(
                            Desired,
                            Alpha
                        )
            end

        --------------------------------------------------------
        -- AIM OVERLAY
        --------------------------------------------------------

        local OldAimOverlay =
            game:
                GetService(
                    "CoreGui"
                ):
                FindFirstChild(
                    "CART3R_AIM_OVERLAY"
                )

        if OldAimOverlay then

            pcall(
                function()

                    OldAimOverlay:
                        Destroy()
                end
            )
        end

        CTX.AimOverlay =
            Instance.new(
                "ScreenGui"
            )

        CTX.AimOverlay.Name =
            "CART3R_AIM_OVERLAY"

        CTX.AimOverlay.IgnoreGuiInset =
            true

        CTX.AimOverlay.ResetOnSpawn =
            false

        CTX.AimOverlay.DisplayOrder =
            999

        pcall(
            function()

                CTX.AimOverlay.Parent =
                    game:GetService(
                        "CoreGui"
                    )
            end
        )

        if not CTX.AimOverlay.Parent then

            CTX.AimOverlay.Parent =
                LocalPlayer:
                    WaitForChild(
                        "PlayerGui"
                    )
        end

        --------------------------------------------------------
        -- FOV
        --------------------------------------------------------

        CTX.AimFOVCircle =
            Instance.new(
                "Frame"
            )

        CTX.AimFOVCircle.Name =
            "FOV"

        CTX.AimFOVCircle.AnchorPoint =
            Vector2.new(
                0.5,
                0.5
            )

        CTX.AimFOVCircle.BackgroundTransparency =
            1

        CTX.AimFOVCircle.Visible =
            false

        CTX.AimFOVCircle.Parent =
            CTX.AimOverlay

        local FOVCorner =
            Instance.new(
                "UICorner"
            )

        FOVCorner.CornerRadius =
            UDim.new(
                1,
                0
            )

        FOVCorner.Parent =
            CTX.AimFOVCircle

        CTX.AimFOVStroke =
            Instance.new(
                "UIStroke"
            )

        CTX.AimFOVStroke.Thickness =
            1.4

        CTX.AimFOVStroke.Transparency =
            0.12

        CTX.AimFOVStroke.Parent =
            CTX.AimFOVCircle

        --------------------------------------------------------
-- TARGET RETICLE
-- CART3R 红黑旋转锁定瞄准镜
--------------------------------------------------------

CTX.AimTargetDot =
    Instance.new("Frame")

CTX.AimTargetDot.Name =
    "CART3R_TargetReticle"

CTX.AimTargetDot.AnchorPoint =
    Vector2.new(0.5, 0.5)

CTX.AimTargetDot.Size =
    UDim2.fromOffset(58, 58)

CTX.AimTargetDot.BackgroundTransparency =
    1

CTX.AimTargetDot.BorderSizePixel =
    0

CTX.AimTargetDot.Visible =
    false

CTX.AimTargetDot.ZIndex =
    20

CTX.AimTargetDot.Parent =
    CTX.AimOverlay


--------------------------------------------------------
-- 外层柔光
--------------------------------------------------------

CTX.AimReticleGlow =
    Instance.new("Frame")

CTX.AimReticleGlow.Name =
    "Glow"

CTX.AimReticleGlow.AnchorPoint =
    Vector2.new(0.5, 0.5)

CTX.AimReticleGlow.Position =
    UDim2.fromScale(0.5, 0.5)

CTX.AimReticleGlow.Size =
    UDim2.fromOffset(54, 54)

CTX.AimReticleGlow.BackgroundTransparency =
    1

CTX.AimReticleGlow.ZIndex =
    20

CTX.AimReticleGlow.Parent =
    CTX.AimTargetDot


local AimReticleGlowCorner =
    Instance.new("UICorner")

AimReticleGlowCorner.CornerRadius =
    UDim.new(1, 0)

AimReticleGlowCorner.Parent =
    CTX.AimReticleGlow


CTX.AimReticleGlowStroke =
    Instance.new("UIStroke")

CTX.AimReticleGlowStroke.Thickness =
    5

CTX.AimReticleGlowStroke.Transparency =
    0.82

CTX.AimReticleGlowStroke.Color =
    CTX.C.AccentBright

CTX.AimReticleGlowStroke.Parent =
    CTX.AimReticleGlow


--------------------------------------------------------
-- 外层旋转环
--------------------------------------------------------

CTX.AimReticleOuter =
    Instance.new("Frame")

CTX.AimReticleOuter.Name =
    "OuterRotator"

CTX.AimReticleOuter.AnchorPoint =
    Vector2.new(0.5, 0.5)

CTX.AimReticleOuter.Position =
    UDim2.fromScale(0.5, 0.5)

CTX.AimReticleOuter.Size =
    UDim2.fromOffset(48, 48)

CTX.AimReticleOuter.BackgroundTransparency =
    1

CTX.AimReticleOuter.ZIndex =
    22

CTX.AimReticleOuter.Parent =
    CTX.AimTargetDot


local AimOuterCorner =
    Instance.new("UICorner")

AimOuterCorner.CornerRadius =
    UDim.new(1, 0)

AimOuterCorner.Parent =
    CTX.AimReticleOuter


CTX.AimReticleOuterStroke =
    Instance.new("UIStroke")

CTX.AimReticleOuterStroke.Thickness =
    1.7

CTX.AimReticleOuterStroke.Transparency =
    0.08

CTX.AimReticleOuterStroke.Color =
    CTX.C.AccentBright

CTX.AimReticleOuterStroke.Parent =
    CTX.AimReticleOuter


local AimOuterGradient =
    Instance.new("UIGradient")

AimOuterGradient.Rotation =
    45

AimOuterGradient.Transparency =
    NumberSequence.new({

        NumberSequenceKeypoint.new(
            0,
            0.05
        ),

        NumberSequenceKeypoint.new(
            0.20,
            0.78
        ),

        NumberSequenceKeypoint.new(
            0.50,
            0.12
        ),

        NumberSequenceKeypoint.new(
            0.72,
            0.88
        ),

        NumberSequenceKeypoint.new(
            1,
            0.05
        ),
    })

AimOuterGradient.Parent =
    CTX.AimReticleOuterStroke


--------------------------------------------------------
-- 外圈四个旋转刻度
--------------------------------------------------------

CTX.AimReticleTicks = {}

local TickData = {

    {
        Position = UDim2.new(0.5, -1, 0, -4),
        Size = UDim2.fromOffset(2, 10),
    },

    {
        Position = UDim2.new(0.5, -1, 1, -6),
        Size = UDim2.fromOffset(2, 10),
    },

    {
        Position = UDim2.new(0, -4, 0.5, -1),
        Size = UDim2.fromOffset(10, 2),
    },

    {
        Position = UDim2.new(1, -6, 0.5, -1),
        Size = UDim2.fromOffset(10, 2),
    },
}

for Index, Data in ipairs(TickData) do

    local Tick =
        Instance.new("Frame")

    Tick.Name =
        "Tick_" .. Index

    Tick.Position =
        Data.Position

    Tick.Size =
        Data.Size

    Tick.BorderSizePixel =
        0

    Tick.BackgroundColor3 =
        CTX.C.AccentBright

    Tick.BackgroundTransparency =
        0.03

    Tick.ZIndex =
        23

    Tick.Parent =
        CTX.AimReticleOuter


    local TickCorner =
        Instance.new("UICorner")

    TickCorner.CornerRadius =
        UDim.new(1, 0)

    TickCorner.Parent =
        Tick


    table.insert(
        CTX.AimReticleTicks,
        Tick
    )
end


--------------------------------------------------------
-- 外圈四个小菱形 / 战术标记
--------------------------------------------------------

local function CreateAimDiamond(
    X,
    Y
)

    local Diamond =
        Instance.new("Frame")

    Diamond.AnchorPoint =
        Vector2.new(0.5, 0.5)

    Diamond.Position =
        UDim2.fromScale(X, Y)

    Diamond.Size =
        UDim2.fromOffset(5, 5)

    Diamond.Rotation =
        45

    Diamond.BorderSizePixel =
        0

    Diamond.BackgroundColor3 =
        CTX.C.AccentBright

    Diamond.BackgroundTransparency =
        0.05

    Diamond.ZIndex =
        24

    Diamond.Parent =
        CTX.AimReticleOuter


    local Corner =
        Instance.new("UICorner")

    Corner.CornerRadius =
        UDim.new(0, 1)

    Corner.Parent =
        Diamond

    return Diamond
end


CTX.AimDiamond1 =
    CreateAimDiamond(
        0.15,
        0.15
    )

CTX.AimDiamond2 =
    CreateAimDiamond(
        0.85,
        0.15
    )

CTX.AimDiamond3 =
    CreateAimDiamond(
        0.15,
        0.85
    )

CTX.AimDiamond4 =
    CreateAimDiamond(
        0.85,
        0.85
    )


--------------------------------------------------------
-- 内圈
--------------------------------------------------------

CTX.AimReticleInner =
    Instance.new("Frame")

CTX.AimReticleInner.Name =
    "InnerReticle"

CTX.AimReticleInner.AnchorPoint =
    Vector2.new(0.5, 0.5)

CTX.AimReticleInner.Position =
    UDim2.fromScale(0.5, 0.5)

CTX.AimReticleInner.Size =
    UDim2.fromOffset(25, 25)

CTX.AimReticleInner.BackgroundTransparency =
    1

CTX.AimReticleInner.ZIndex =
    25

CTX.AimReticleInner.Parent =
    CTX.AimTargetDot


local AimInnerCorner =
    Instance.new("UICorner")

AimInnerCorner.CornerRadius =
    UDim.new(1, 0)

AimInnerCorner.Parent =
    CTX.AimReticleInner


CTX.AimReticleInnerStroke =
    Instance.new("UIStroke")

CTX.AimReticleInnerStroke.Thickness =
    1.25

CTX.AimReticleInnerStroke.Transparency =
    0.18

CTX.AimReticleInnerStroke.Color =
    CTX.C.AccentBright

CTX.AimReticleInnerStroke.Parent =
    CTX.AimReticleInner


--------------------------------------------------------
-- 中间黑色空心区域
--------------------------------------------------------

CTX.AimReticleCenter =
    Instance.new("Frame")

CTX.AimReticleCenter.AnchorPoint =
    Vector2.new(0.5, 0.5)

CTX.AimReticleCenter.Position =
    UDim2.fromScale(0.5, 0.5)

CTX.AimReticleCenter.Size =
    UDim2.fromOffset(9, 9)

CTX.AimReticleCenter.BackgroundColor3 =
    CTX.C.Dark

CTX.AimReticleCenter.BackgroundTransparency =
    0.35

CTX.AimReticleCenter.BorderSizePixel =
    0

CTX.AimReticleCenter.ZIndex =
    27

CTX.AimReticleCenter.Parent =
    CTX.AimTargetDot


local AimCenterCorner =
    Instance.new("UICorner")

AimCenterCorner.CornerRadius =
    UDim.new(1, 0)

AimCenterCorner.Parent =
    CTX.AimReticleCenter


CTX.AimReticleCenterStroke =
    Instance.new("UIStroke")

CTX.AimReticleCenterStroke.Thickness =
    1.2

CTX.AimReticleCenterStroke.Transparency =
    0.05

CTX.AimReticleCenterStroke.Color =
    CTX.C.AccentBright

CTX.AimReticleCenterStroke.Parent =
    CTX.AimReticleCenter


--------------------------------------------------------
-- 十字缺口
--------------------------------------------------------

CTX.AimReticleCrossParts = {}

local CrossData = {

    {
        Position = UDim2.new(0.5, -1, 0.5, -19),
        Size = UDim2.fromOffset(2, 8),
    },

    {
        Position = UDim2.new(0.5, -1, 0.5, 11),
        Size = UDim2.fromOffset(2, 8),
    },

    {
        Position = UDim2.new(0.5, -19, 0.5, -1),
        Size = UDim2.fromOffset(8, 2),
    },

    {
        Position = UDim2.new(0.5, 11, 0.5, -1),
        Size = UDim2.fromOffset(8, 2),
    },
}

for Index, Data in ipairs(CrossData) do

    local Cross =
        Instance.new("Frame")

    Cross.Name =
        "Cross_" .. Index

    Cross.Position =
        Data.Position

    Cross.Size =
        Data.Size

    Cross.BorderSizePixel =
        0

    Cross.BackgroundColor3 =
        CTX.C.AccentBright

    Cross.ZIndex =
        26

    Cross.Parent =
        CTX.AimTargetDot


    local CrossCorner =
        Instance.new("UICorner")

    CrossCorner.CornerRadius =
        UDim.new(1, 0)

    CrossCorner.Parent =
        Cross


    table.insert(
        CTX.AimReticleCrossParts,
        Cross
    )
end

        --------------------------------------------------------
        -- LINE
        --------------------------------------------------------

        CTX.AimLine =
            Instance.new(
                "Frame"
            )

        CTX.AimLine.AnchorPoint =
            Vector2.new(
                0,
                0.5
            )

        CTX.AimLine.BorderSizePixel =
            0

        CTX.AimLine.Visible =
            false

        CTX.AimLine.Parent =
            CTX.AimOverlay

        --------------------------------------------------------
        -- FORCE INITIAL HIDE
        --------------------------------------------------------

        CTX.AimFOVCircle.Visible =
            false

        CTX.AimTargetDot.Visible =
            false

        CTX.AimLine.Visible =
            false

        --------------------------------------------------------
        -- UPDATE OVERLAY
        -- ★ V8修复核心
        --------------------------------------------------------

        CTX.UpdateAimOverlay =
            function(
                Player,
                Part
            )

                local Camera =
                    workspace.CurrentCamera

                if not Camera then

                    CTX.AimFOVCircle.Visible =
                        false

                    CTX.AimTargetDot.Visible =
                        false

                    CTX.AimLine.Visible =
                        false

                    return
                end

                ------------------------------------------------
                -- AIM MASTER
                ------------------------------------------------

                local AimEnabled =
                    Library.Toggles.AimEnabled
                    and
                    Library.Toggles.AimEnabled.Value
                    ==
                    true

                ------------------------------------------------
                -- ★ AIM OFF = EVERYTHING OFF
                ------------------------------------------------

                if not AimEnabled then

                    CTX.AimFOVCircle.Visible =
                        false

                    CTX.AimTargetDot.Visible =
                        false

                    CTX.AimLine.Visible =
                        false

                    return
                end

                local Center =
                    Vector2.new(
                        Camera.ViewportSize.X / 2,
                        Camera.ViewportSize.Y / 2
                    )

                local FOV =
                    tonumber(
                        Library.Options.AimFOV
                        and
                        Library.Options.AimFOV.Value
                    )
                    or
                    180

                local FOVColor =
                    Library.Options.AimFOVColor
                    and
                    Library.Options.AimFOVColor.Value
                    or
                    CTX.C.AccentBright

                local TargetColor =
                    Library.Options.AimTargetColor
                    and
                    Library.Options.AimTargetColor.Value
                    or
                    CTX.C.AccentBright

                ------------------------------------------------
                -- FOV
                ------------------------------------------------

                CTX.AimFOVCircle.Size =
                    UDim2.fromOffset(
                        FOV * 2,
                        FOV * 2
                    )

                CTX.AimFOVCircle.Position =
                    UDim2.fromOffset(
                        Center.X,
                        Center.Y
                    )

                CTX.AimFOVCircle.Visible =
                    AimEnabled
                    and
                    Library.Toggles.AimShowFOV
                    and
                    Library.Toggles.AimShowFOV.Value
                    ==
                    true

                CTX.AimFOVStroke.Color =
                    FOVColor

                ------------------------------------------------
                -- NO TARGET
                ------------------------------------------------

                if
                    not Player
                    or
                    not Part
                then

                    CTX.AimTargetDot.Visible =
                        false

                    CTX.AimLine.Visible =
                        false

                    return
                end

                ------------------------------------------------
                -- TARGET POSITION
                ------------------------------------------------

                local Screen,
                    Visible =
                    Camera:
                        WorldToViewportPoint(
                            Part.Position
                        )

                if
                    not Visible
                    or
                    Screen.Z <= 0
                then

                    CTX.AimTargetDot.Visible =
                        false

                    CTX.AimLine.Visible =
                        false

                    return
                end

                local TargetPoint =
                    Vector2.new(
                        Screen.X,
                        Screen.Y
                    )

                ------------------------------------------------
-- CART3R TARGET RETICLE
------------------------------------------------

CTX.AimTargetDot.Position =
    UDim2.fromOffset(
        TargetPoint.X,
        TargetPoint.Y
    )


------------------------------------------------
-- 使用自瞄设置中的目标颜色
------------------------------------------------

CTX.AimReticleOuterStroke.Color =
    TargetColor

CTX.AimReticleInnerStroke.Color =
    TargetColor

CTX.AimReticleCenterStroke.Color =
    TargetColor

CTX.AimReticleGlowStroke.Color =
    TargetColor


for _, Tick in ipairs(
    CTX.AimReticleTicks
    or
    {}
) do

    Tick.BackgroundColor3 =
        TargetColor
end


for _, Cross in ipairs(
    CTX.AimReticleCrossParts
    or
    {}
) do

    Cross.BackgroundColor3 =
        TargetColor
end


if CTX.AimDiamond1 then
    CTX.AimDiamond1.BackgroundColor3 =
        TargetColor
end

if CTX.AimDiamond2 then
    CTX.AimDiamond2.BackgroundColor3 =
        TargetColor
end

if CTX.AimDiamond3 then
    CTX.AimDiamond3.BackgroundColor3 =
        TargetColor
end

if CTX.AimDiamond4 then
    CTX.AimDiamond4.BackgroundColor3 =
        TargetColor
end


------------------------------------------------
-- 旋转动画
------------------------------------------------

local AimReticleTime =
    os.clock()

-- 外圈顺时针旋转
CTX.AimReticleOuter.Rotation =
    (
        AimReticleTime
        *
        95
    )
    %
    360

-- 内圈反方向慢速旋转
CTX.AimReticleInner.Rotation =
    (
        -AimReticleTime
        *
        50
    )
    %
    360


------------------------------------------------
-- 呼吸辉光
------------------------------------------------

local AimPulse =
    (
        math.sin(
            AimReticleTime
            *
            5
        )
        +
        1
    )
    /
    2

CTX.AimReticleGlow.Size =
    UDim2.fromOffset(
        52
        +
        AimPulse
        *
        5,

        52
        +
        AimPulse
        *
        5
    )

CTX.AimReticleGlowStroke.Transparency =
    0.78
    +
    (
        AimPulse
        *
        0.12
    )


------------------------------------------------
-- SHOW
------------------------------------------------

CTX.AimTargetDot.Visible =
    Library.Toggles.AimShowDot
    and
    Library.Toggles.AimShowDot.Value
    ==
    true

                ------------------------------------------------
                -- LINE
                ------------------------------------------------

                local Difference =
                    TargetPoint
                    -
                    Center

                local Length =
                    Difference.Magnitude

                local Angle =
                    math.deg(
                        math.atan2(
                            Difference.Y,
                            Difference.X
                        )
                    )

                CTX.AimLine.Position =
                    UDim2.fromOffset(
                        Center.X,
                        Center.Y
                    )

                CTX.AimLine.Size =
                    UDim2.fromOffset(
                        Length,
                        2
                    )

                CTX.AimLine.Rotation =
                    Angle

                CTX.AimLine.BackgroundColor3 =
                    TargetColor

                CTX.AimLine.Visible =
                    Library.Toggles.AimShowLine
                    and
                    Library.Toggles.AimShowLine.Value
                    ==
                    true
            end

        --------------------------------------------------------
        -- AIM ENABLED CHANGED
        --------------------------------------------------------

        if
            Library.Toggles.AimEnabled
        then

            Library.Toggles.AimEnabled:
                OnChanged(
                    function()

                        if
                            not Library.Toggles.AimEnabled.Value
                        then

                            CTX.AimCurrentTarget =
                                nil

                            CTX.AimFOVCircle.Visible =
                                false

                            CTX.AimTargetDot.Visible =
                                false

                            CTX.AimLine.Visible =
                                false

                            if CTX.AimStatusLabel then

                                CTX.AimStatusLabel:
                                    SetText(
                                        "状态：未启用"
                                    )
                            end

                            if CTX.PreviewState then

                                CTX.PreviewState.Text =
                                    "○ 未启用"
                            end
                        end
                    end
                )
        end

        --------------------------------------------------------
        -- AIM LOOP
        --------------------------------------------------------

        CTX.AimConnection =
            RunService.RenderStepped:
                Connect(
                    function()

                        if CTX.Unloaded then
                            return
                        end

                        local Enabled =
                            Library.Toggles.AimEnabled
                            and
                            Library.Toggles.AimEnabled.Value

                        ------------------------------------------------
                        -- DISABLED
                        ------------------------------------------------

                        if not Enabled then

                            CTX.AimCurrentTarget =
                                nil

                            CTX.AimFOVCircle.Visible =
                                false

                            CTX.AimTargetDot.Visible =
                                false

                            CTX.AimLine.Visible =
                                false

                            if CTX.AimStatusLabel then

                                CTX.AimStatusLabel:
                                    SetText(
                                        "状态：未启用"
                                    )
                            end

                            if CTX.PreviewState then

                                CTX.PreviewState.Text =
                                    "○ 未启用"
                            end

                            if CTX.PreviewName then

                                CTX.PreviewName.Text =
                                    "暂无目标"
                            end

                            if CTX.PreviewHealth then

                                CTX.PreviewHealth.Text =
                                    "--"
                            end

                            if CTX.PreviewDistance then

                                CTX.PreviewDistance.Text =
                                    "-- studs"
                            end

                            if CTX.PreviewHealthBarFill then

                                CTX.PreviewHealthBarFill.Size =
                                    UDim2.new(
                                        1,
                                        0,
                                        0,
                                        0
                                    )
                            end

                            return
                        end

                        ------------------------------------------------
                        -- WAIT ACTIVATION
                        ------------------------------------------------

                        if
                            not CTX.IsAimActivationActive()
                        then

                            CTX.AimCurrentTarget =
                                nil

                            CTX.UpdateAimOverlay(
                                nil,
                                nil
                            )

                            if CTX.AimStatusLabel then

                                CTX.AimStatusLabel:
                                    SetText(
                                        "状态：等待触发"
                                    )
                            end

                            if CTX.PreviewState then

                                CTX.PreviewState.Text =
                                    "○ 等待"
                            end

                            return
                        end

                        ------------------------------------------------
                        -- FIND TARGET
                        ------------------------------------------------

                        local Player,
                            Part =
                            CTX.FindAimTarget()

                        CTX.AimCurrentTarget =
                            Player

                        CTX.UpdateAimOverlay(
                            Player,
                            Part
                        )

                        ------------------------------------------------
                        -- TARGET FOUND
                        ------------------------------------------------

                        if
                            Player
                            and
                            Part
                        then

                            CTX.ApplyAim(
                                Part
                            )

                            if CTX.AimStatusLabel then

                                CTX.AimStatusLabel:
                                    SetText(
                                        "状态：锁定 "
                                        ..
                                        Player.Name
                                    )
                            end

                            if CTX.PreviewState then

                                CTX.PreviewState.Text =
                                    "● 已锁定"
                            end

                            if CTX.PreviewName then

                                CTX.PreviewName.Text =
                                    Player.DisplayName
                                    ..
                                    " (@"
                                    ..
                                    Player.Name
                                    ..
                                    ")"
                            end

                            local Character =
                                Player.Character

                            local Humanoid =
                                Character
                                and
                                Character:
                                    FindFirstChildOfClass(
                                        "Humanoid"
                                    )

                            local Root =
                                Character
                                and
                                (
                                    Character:
                                        FindFirstChild(
                                            "HumanoidRootPart"
                                        )
                                    or
                                    Character:
                                        FindFirstChild(
                                            "Torso"
                                        )
                                )

                            local LocalRoot =
                                CTX.GetRootPart()

                            if
                                Humanoid
                                and
                                CTX.PreviewHealth
                            then

                                local Health =
                                    math.max(
                                        0,
                                        Humanoid.Health
                                    )

                                local MaxHealth =
                                    math.max(
                                        1,
                                        Humanoid.MaxHealth
                                    )

                                local Ratio =
                                    math.clamp(
                                        Health
                                        /
                                        MaxHealth,
                                        0,
                                        1
                                    )

                                CTX.PreviewHealth.Text =
                                    tostring(
                                        math.floor(
                                            Health
                                        )
                                    )

                                if CTX.PreviewHealthBarFill then

                                    CTX.PreviewHealthBarFill.Size =
                                        UDim2.new(
                                            1,
                                            0,
                                            Ratio,
                                            0
                                        )
                                end
                            end

                            if
                                Root
                                and
                                LocalRoot
                                and
                                CTX.PreviewDistance
                            then

                                CTX.PreviewDistance.Text =
                                    tostring(
                                        math.floor(
                                            (
                                                Root.Position
                                                -
                                                LocalRoot.Position
                                            ).Magnitude
                                        )
                                    )
                                    ..
                                    " studs"
                            end

                        ------------------------------------------------
                        -- NO TARGET
                        ------------------------------------------------

                        else

                            if CTX.AimStatusLabel then

                                CTX.AimStatusLabel:
                                    SetText(
                                        "状态：范围内无目标"
                                    )
                            end

                            if CTX.PreviewState then

                                CTX.PreviewState.Text =
                                    "○ 无目标"
                            end

                            if CTX.PreviewName then

                                CTX.PreviewName.Text =
                                    "暂无目标"
                            end

                            if CTX.PreviewHealth then

                                CTX.PreviewHealth.Text =
                                    "--"
                            end

                            if CTX.PreviewDistance then

                                CTX.PreviewDistance.Text =
                                    "-- studs"
                            end

                            if CTX.PreviewHealthBarFill then

                                CTX.PreviewHealthBarFill.Size =
                                    UDim2.new(
                                        1,
                                        0,
                                        0,
                                        0
                                    )
                            end
                        end
                    end
                )

        print(
            "[CART3R] Aim V8 ready"
        )
    end
)

--============================================================
-- WORLD RUNTIME
--============================================================

CART3R_Module(
    "WORLD RUNTIME",

    function()

        local Lighting =
            CTX.Lighting

        local Library =
            CTX.Library

        --------------------------------------------------------
        -- ORIGINAL
        --------------------------------------------------------

        CTX.WorldOriginal = {

            Brightness =
                Lighting.Brightness,

            ClockTime =
                Lighting.ClockTime,

            FogEnd =
                Lighting.FogEnd,

            FogStart =
                Lighting.FogStart,

            Ambient =
                Lighting.Ambient,

            OutdoorAmbient =
                Lighting.OutdoorAmbient,

            GlobalShadows =
                Lighting.GlobalShadows,
        }

        CTX.WorldEffectBackup =
            setmetatable(
                {},
                {
                    __mode = "k",
                }
            )

        --------------------------------------------------------
        -- EFFECTS
        --------------------------------------------------------

        CTX.UpdateWorldEffects =
            function()

                local Enabled =
                    Library.Toggles.WorldEnabled
                    and
                    Library.Toggles.WorldEnabled.Value

                if not Enabled then
                    return
                end

                local RemoveBlur =
                    Library.Toggles.RemoveBlur
                    and
                    Library.Toggles.RemoveBlur.Value

                local RemoveAtmosphere =
                    Library.Toggles.RemoveAtmosphere
                    and
                    Library.Toggles.RemoveAtmosphere.Value

                for _,
                    Effect
                in ipairs(
                    Lighting:GetChildren()
                ) do

                    if
                        Effect:IsA(
                            "BlurEffect"
                        )
                    then

                        if
                            CTX.WorldEffectBackup[
                                Effect
                            ]
                            ==
                            nil
                        then

                            CTX.WorldEffectBackup[
                                Effect
                            ] =
                                Effect.Enabled
                        end

                        if RemoveBlur then

                            Effect.Enabled =
                                false

                        elseif
                            type(
                                CTX.WorldEffectBackup[
                                    Effect
                                ]
                            )
                            ==
                            "boolean"
                        then

                            Effect.Enabled =
                                CTX.WorldEffectBackup[
                                    Effect
                                ]
                        end
                    end

                    if
                        Effect:IsA(
                            "Atmosphere"
                        )
                    then

                        if
                            CTX.WorldEffectBackup[
                                Effect
                            ]
                            ==
                            nil
                        then

                            CTX.WorldEffectBackup[
                                Effect
                            ] = {

                                Density =
                                    Effect.Density,

                                Haze =
                                    Effect.Haze,
                            }
                        end

                        if RemoveAtmosphere then

                            Effect.Density =
                                0

                            Effect.Haze =
                                0

                        else

                            local Backup =
                                CTX.WorldEffectBackup[
                                    Effect
                                ]

                            if
                                type(Backup)
                                ==
                                "table"
                            then

                                Effect.Density =
                                    Backup.Density

                                Effect.Haze =
                                    Backup.Haze
                            end
                        end
                    end
                end
            end

        --------------------------------------------------------
        -- APPLY
        --------------------------------------------------------

        CTX.ApplyWorldSettings =
            function()

                if
                    not Library.Toggles.WorldEnabled
                    or
                    not Library.Toggles.WorldEnabled.Value
                then

                    return
                end

                local Brightness =
                    tonumber(
                        Library.Options.BrightnessValue
                        and
                        Library.Options.BrightnessValue.Value
                    )
                    or
                    2

                local Clock =
                    tonumber(
                        Library.Options.ClockTimeValue
                        and
                        Library.Options.ClockTimeValue.Value
                    )
                    or
                    14

                local Preset =
                    Library.Options.WorldPreset
                    and
                    Library.Options.WorldPreset.Value
                    or
                    "默认"

                ------------------------------------------------
                -- START FROM ORIGINAL
                ------------------------------------------------

                Lighting.Brightness =
                    Brightness

                Lighting.ClockTime =
                    Clock

                Lighting.Ambient =
                    CTX.WorldOriginal.Ambient

                Lighting.OutdoorAmbient =
                    CTX.WorldOriginal.OutdoorAmbient

                Lighting.GlobalShadows =
                    CTX.WorldOriginal.GlobalShadows

                Lighting.FogStart =
                    CTX.WorldOriginal.FogStart

                Lighting.FogEnd =
                    CTX.WorldOriginal.FogEnd

                ------------------------------------------------
                -- FULL BRIGHT
                ------------------------------------------------

                if
                    Library.Toggles.FullBright
                    and
                    Library.Toggles.FullBright.Value
                then

                    Lighting.Brightness =
                        math.max(
                            Brightness,
                            3
                        )

                    Lighting.Ambient =
                        Color3.fromRGB(
                            190,
                            190,
                            190
                        )

                    Lighting.OutdoorAmbient =
                        Color3.fromRGB(
                            190,
                            190,
                            190
                        )

                    Lighting.GlobalShadows =
                        false
                end

                ------------------------------------------------
                -- FOG
                ------------------------------------------------

                if
                    Library.Toggles.RemoveFog
                    and
                    Library.Toggles.RemoveFog.Value
                then

                    Lighting.FogStart =
                        0

                    Lighting.FogEnd =
                        1000000
                end

                ------------------------------------------------
                -- PRESET
                ------------------------------------------------

                if Preset == "夜晚" then

                    Lighting.ClockTime =
                        0

                    Lighting.Ambient =
                        Color3.fromRGB(
                            45,
                            45,
                            65
                        )

                    Lighting.OutdoorAmbient =
                        Color3.fromRGB(
                            35,
                            35,
                            55
                        )

                elseif Preset == "深红" then

                    Lighting.ClockTime =
                        20

                    Lighting.Ambient =
                        Color3.fromRGB(
                            80,
                            12,
                            20
                        )

                    Lighting.OutdoorAmbient =
                        Color3.fromRGB(
                            45,
                            5,
                            10
                        )

                elseif Preset == "黑暗" then

                    Lighting.ClockTime =
                        1

                    Lighting.Brightness =
                        0.6

                    Lighting.Ambient =
                        Color3.fromRGB(
                            10,
                            10,
                            12
                        )

                    Lighting.OutdoorAmbient =
                        Color3.fromRGB(
                            5,
                            5,
                            7
                        )

                elseif Preset == "明亮" then

                    Lighting.ClockTime =
                        13

                    Lighting.Brightness =
                        math.max(
                            4,
                            Brightness
                        )

                    Lighting.Ambient =
                        Color3.fromRGB(
                            200,
                            200,
                            200
                        )

                    Lighting.OutdoorAmbient =
                        Color3.fromRGB(
                            190,
                            190,
                            190
                        )
                end


                ------------------------------------------------
                -- WEATHER ENVIRONMENT
                -- 天气直接加载进原来的环境系统
                ------------------------------------------------

                local Weather =
                    Library.Options.WeatherMode
                    and
                    Library.Options.WeatherMode.Value
                    or
                    "关闭"

                ------------------------------------------------
                -- RAIN
                ------------------------------------------------

                if Weather == "下雨" then

                    Lighting.ClockTime =
                        17

                    Lighting.Brightness =
                        1.45

                    Lighting.Ambient =
                        Color3.fromRGB(
                            88,
                            94,
                            105
                        )

                    Lighting.OutdoorAmbient =
                        Color3.fromRGB(
                            72,
                            79,
                            90
                        )

                    Lighting.GlobalShadows =
                        true

                    if
                        not (
                            Library.Toggles.RemoveFog
                            and
                            Library.Toggles.RemoveFog.Value
                        )
                    then

                        Lighting.FogStart =
                            15

                        Lighting.FogEnd =
                            520

                        Lighting.FogColor =
                            Color3.fromRGB(
                                115,
                                125,
                                138
                            )
                    end

                ------------------------------------------------
                -- SNOW
                ------------------------------------------------

                elseif Weather == "下雪" then

                    Lighting.ClockTime =
                        11.5

                    Lighting.Brightness =
                        2.35

                    Lighting.Ambient =
                        Color3.fromRGB(
                            178,
                            186,
                            200
                        )

                    Lighting.OutdoorAmbient =
                        Color3.fromRGB(
                            165,
                            178,
                            195
                        )

                    Lighting.GlobalShadows =
                        true

                    if
                        not (
                            Library.Toggles.RemoveFog
                            and
                            Library.Toggles.RemoveFog.Value
                        )
                    then

                        Lighting.FogStart =
                            30

                        Lighting.FogEnd =
                            650

                        Lighting.FogColor =
                            Color3.fromRGB(
                                205,
                                216,
                                230
                            )
                    end

                ------------------------------------------------
                -- THUNDERSTORM
                ------------------------------------------------

                elseif Weather == "雷暴" then

                    Lighting.ClockTime =
                        20

                    Lighting.Brightness =
                        CTX.WeatherFlash
                        and
                        4.8
                        or
                        0.85

                    Lighting.Ambient =
                        CTX.WeatherFlash
                        and
                        Color3.fromRGB(
                            205,
                            215,
                            255
                        )
                        or
                        Color3.fromRGB(
                            38,
                            43,
                            58
                        )

                    Lighting.OutdoorAmbient =
                        CTX.WeatherFlash
                        and
                        Color3.fromRGB(
                            180,
                            195,
                            255
                        )
                        or
                        Color3.fromRGB(
                            25,
                            31,
                            46
                        )

                    Lighting.GlobalShadows =
                        true

                    if
                        not (
                            Library.Toggles.RemoveFog
                            and
                            Library.Toggles.RemoveFog.Value
                        )
                    then

                        Lighting.FogStart =
                            8

                        Lighting.FogEnd =
                            320

                        Lighting.FogColor =
                            Color3.fromRGB(
                                65,
                                72,
                                88
                            )
                    end

                ------------------------------------------------
                -- SAKURA
                ------------------------------------------------

                elseif Weather == "樱花" then

                    Lighting.ClockTime =
                        15

                    Lighting.Brightness =
                        2.7

                    Lighting.Ambient =
                        Color3.fromRGB(
                            205,
                            178,
                            190
                        )

                    Lighting.OutdoorAmbient =
                        Color3.fromRGB(
                            190,
                            165,
                            180
                        )

                    Lighting.GlobalShadows =
                        true

                    if
                        not (
                            Library.Toggles.RemoveFog
                            and
                            Library.Toggles.RemoveFog.Value
                        )
                    then

                        Lighting.FogStart =
                            70

                        Lighting.FogEnd =
                            900

                        Lighting.FogColor =
                            Color3.fromRGB(
                                230,
                                196,
                                210
                            )
                    end
                end

                ------------------------------------------------
                -- REMOVE FOG 必须最后处理
                ------------------------------------------------

                if
                    Library.Toggles.RemoveFog
                    and
                    Library.Toggles.RemoveFog.Value
                then

                    Lighting.FogStart =
                        0

                    Lighting.FogEnd =
                        1000000
                end

                CTX.UpdateWorldEffects()
                
                end

        --------------------------------------------------------
        -- RESTORE
        --------------------------------------------------------

        CTX.RestoreWorld =
            function()

                local Original =
                    CTX.WorldOriginal

                pcall(
                    function()

                        Lighting.Brightness =
                            Original.Brightness

                        Lighting.ClockTime =
                            Original.ClockTime

                        Lighting.FogEnd =
                            Original.FogEnd

                        Lighting.FogStart =
                            Original.FogStart

                        Lighting.Ambient =
                            Original.Ambient

                        Lighting.OutdoorAmbient =
                            Original.OutdoorAmbient

                        Lighting.GlobalShadows =
                            Original.GlobalShadows
                    end
                )

                for Effect,
                    Backup
                in pairs(
                    CTX.WorldEffectBackup
                ) do

                    if
                        Effect
                        and
                        Effect.Parent
                    then

                        pcall(
                            function()

                                if
                                    Effect:IsA(
                                        "BlurEffect"
                                    )
                                    and
                                    type(Backup)
                                    ==
                                    "boolean"
                                then

                                    Effect.Enabled =
                                        Backup
                                end

                                if
                                    Effect:IsA(
                                        "Atmosphere"
                                    )
                                    and
                                    type(Backup)
                                    ==
                                    "table"
                                then

                                    Effect.Density =
                                        Backup.Density

                                    Effect.Haze =
                                        Backup.Haze
                                end
                            end
                        )
                    end
                end
            end

        --------------------------------------------------------
        -- TOGGLE
        --------------------------------------------------------

        if
            Library.Toggles.WorldEnabled
        then

            Library.Toggles.WorldEnabled:
                OnChanged(
                    function()

                        if
                            Library.Toggles.WorldEnabled.Value
                        then

                            CTX.ApplyWorldSettings()

                        else

                            CTX.RestoreWorld()
                        end
                    end
                )
        end

        --------------------------------------------------------
        -- LOOP
        --------------------------------------------------------

        task.spawn(
            function()

                while
                    not CTX.Unloaded
                    and
                    not Library.Unloaded
                do

                    if
                        Library.Toggles.WorldEnabled
                        and
                        Library.Toggles.WorldEnabled.Value
                    then

                        pcall(
                            CTX.ApplyWorldSettings
                        )
                    end

                    task.wait(
                        0.5
                    )
                end
            end
        )

        print(
            "[CART3R] World runtime ready"
        )
    end
)

--============================================================
-- WEATHER RUNTIME
-- RAIN / SNOW / THUNDER / SAKURA
--============================================================

CART3R_Module(
    "WEATHER RUNTIME",

    function()

        local Library =
            CTX.Library

        local Lighting =
            CTX.Lighting

        local RunService =
            CTX.RunService

        --------------------------------------------------------
        -- STATE
        --------------------------------------------------------

        CTX.WeatherObjects =
            CTX.WeatherObjects
            or
            {}

        CTX.WeatherFlash =
            false

        --------------------------------------------------------
        -- COLOR CORRECTION
        --------------------------------------------------------

        local WeatherColor =
            Lighting:
                FindFirstChild(
                    "CART3R_WeatherColor"
                )

        if not WeatherColor then

            WeatherColor =
                Instance.new(
                    "ColorCorrectionEffect"
                )

            WeatherColor.Name =
                "CART3R_WeatherColor"

            WeatherColor.Enabled =
                false

            WeatherColor.Parent =
                Lighting
        end

        CTX.WeatherColor =
            WeatherColor

        --------------------------------------------------------
        -- DELETE OLD WEATHER
        --------------------------------------------------------

        CTX.ClearWeather =
            function()

                CTX.WeatherFlash =
                    false

                for _,
                    Object
                in ipairs(
                    CTX.WeatherObjects
                ) do

                    if Object then

                        pcall(
                            function()

                                Object:
                                    Destroy()
                            end
                        )
                    end
                end

                table.clear(
                    CTX.WeatherObjects
                )

                if WeatherColor then

                    WeatherColor.Enabled =
                        false

                    WeatherColor.Brightness =
                        0

                    WeatherColor.Contrast =
                        0

                    WeatherColor.Saturation =
                        0

                    WeatherColor.TintColor =
                        Color3.new(
                            1,
                            1,
                            1
                        )
                end
            end

        --------------------------------------------------------
        -- ROOT PART
        --------------------------------------------------------

        local function CreateWeatherRoot()

            local Part =
                Instance.new(
                    "Part"
                )

            Part.Name =
                "CART3R_WeatherRoot"

            Part.Anchored =
                true

            Part.CanCollide =
                false

            Part.CanTouch =
                false

            Part.CanQuery =
                false

            Part.CastShadow =
                false

            Part.Transparency =
                1

            Part.Size =
    Vector3.new(
        140,
        2,
        140
    )

            Part.Parent =
                workspace

            table.insert(
                CTX.WeatherObjects,
                Part
            )

            return Part
        end

        --------------------------------------------------------
        -- COMMON EMITTER
        --------------------------------------------------------

        local function CreateEmitter(
    Parent
)

    local Emitter =
        Instance.new(
            "ParticleEmitter"
        )

    Emitter.Name =
        "CART3R_WeatherEmitter"

    ------------------------------------------------
    -- 先放到天气 Part
    ------------------------------------------------

    Emitter.Parent =
        Parent

    ------------------------------------------------
    -- 基础发射
    ------------------------------------------------

    Emitter.Enabled =
        true

    Emitter.Rate =
        100

    Emitter.Lifetime =
        NumberRange.new(
            2,
            3
        )

    Emitter.Speed =
        NumberRange.new(
            10,
            15
        )

    ------------------------------------------------
    -- 朝下
    ------------------------------------------------

    Emitter.EmissionDirection =
        Enum.NormalId.Bottom

    Emitter.SpreadAngle =
        Vector2.new(
            8,
            8
        )

    ------------------------------------------------
    -- 保证明显可见
    ------------------------------------------------

    Emitter.LightInfluence =
        0

    Emitter.LightEmission =
        0.15

    Emitter.Transparency =
        NumberSequence.new(
            0
        )

    Emitter.Size =
        NumberSequence.new(
            0.7
        )

    ------------------------------------------------
    -- 立即喷一批
    -- 不用等 Rate 慢慢生成
    ------------------------------------------------

    Emitter:
        Emit(
            80
        )

    return Emitter
end

        --------------------------------------------------------
        -- RAIN
        --------------------------------------------------------

        local function CreateRain()

            local Root =
                CreateWeatherRoot()

            local Rain =
                CreateEmitter(
                    Root
                )

            Rain.Name =
                "CART3R_Rain"

            Rain.Texture =
                "rbxasset://textures/particles/sparkles_main.dds"

            Rain.Rate =
                360

            Rain.Lifetime =
                NumberRange.new(
                    1.1,
                    1.55
                )

            Rain.Speed =
                NumberRange.new(
                    70,
                    90
                )

            Rain.Acceleration =
                Vector3.new(
                    3,
                    -70,
                    1
                )

            Rain.Size =
    NumberSequence.new({

        NumberSequenceKeypoint.new(
            0,
            0.35
        ),

        NumberSequenceKeypoint.new(
            1,
            0.20
        ),
    })

Rain.Squash =
    NumberSequence.new(
        6
    )

            Rain.Transparency =
                NumberSequence.new({

                    NumberSequenceKeypoint.new(
                        0,
                        0.25
                    ),

                    NumberSequenceKeypoint.new(
                        0.85,
                        0.35
                    ),

                    NumberSequenceKeypoint.new(
                        1,
                        1
                    ),
                })

            Rain.Color =
                ColorSequence.new(
                    Color3.fromRGB(
                        180,
                        205,
                        230
                    )
                )

            Rain.Orientation =
                Enum.ParticleOrientation.VelocityParallel

            Rain.Drag =
                0

            WeatherColor.Enabled =
                true

            WeatherColor.Brightness =
                -0.06

            WeatherColor.Contrast =
                0.12

            WeatherColor.Saturation =
                -0.3

            WeatherColor.TintColor =
                Color3.fromRGB(
                    200,
                    215,
                    230
                )

            return Root
        end

        --------------------------------------------------------
        -- SNOW
        --------------------------------------------------------

        local function CreateSnow()

            local Root =
                CreateWeatherRoot()

            local Snow =
                CreateEmitter(
                    Root
                )

            Snow.Name =
                "CART3R_Snow"

            Snow.Texture =
                "rbxasset://textures/particles/sparkles_main.dds"

            Snow.Rate =
                135

            Snow.Lifetime =
                NumberRange.new(
                    4,
                    6.5
                )

            Snow.Speed =
                NumberRange.new(
                    7,
                    14
                )

            Snow.Acceleration =
                Vector3.new(
                    1,
                    -4,
                    0
                )

            Snow.SpreadAngle =
                Vector2.new(
                    28,
                    28
                )

            Snow.Size =
    NumberSequence.new({

        NumberSequenceKeypoint.new(
            0,
            0.45
        ),

        NumberSequenceKeypoint.new(
            0.5,
            0.70
        ),

        NumberSequenceKeypoint.new(
            1,
            0.35
        ),
    })

            Snow.Transparency =
                NumberSequence.new({

                    NumberSequenceKeypoint.new(
                        0,
                        0.12
                    ),

                    NumberSequenceKeypoint.new(
                        0.85,
                        0.18
                    ),

                    NumberSequenceKeypoint.new(
                        1,
                        1
                    ),
                })

            Snow.Color =
                ColorSequence.new(
                    Color3.fromRGB(
                        245,
                        250,
                        255
                    )
                )

            Snow.Rotation =
                NumberRange.new(
                    0,
                    360
                )

            Snow.RotSpeed =
                NumberRange.new(
                    -25,
                    25
                )

            WeatherColor.Enabled =
                true

            WeatherColor.Brightness =
                0.035

            WeatherColor.Contrast =
                0.04

            WeatherColor.Saturation =
                -0.22

            WeatherColor.TintColor =
                Color3.fromRGB(
                    225,
                    235,
                    255
                )

            return Root
        end

        --------------------------------------------------------
        -- SAKURA
        --------------------------------------------------------

        local function CreateSakura()

            local Root =
                CreateWeatherRoot()

            local Sakura =
                CreateEmitter(
                    Root
                )

            Sakura.Name =
                "CART3R_Sakura"

            Sakura.Texture =
                "rbxasset://textures/particles/sparkles_main.dds"

            Sakura.Rate =
                70

            Sakura.Lifetime =
                NumberRange.new(
                    5,
                    8
                )

            Sakura.Speed =
                NumberRange.new(
                    5,
                    11
                )

            Sakura.Acceleration =
                Vector3.new(
                    7,
                    -2.5,
                    3
                )

            Sakura.SpreadAngle =
                Vector2.new(
                    35,
                    35
                )

            Sakura.Size =
    NumberSequence.new({

        NumberSequenceKeypoint.new(
            0,
            0.50
        ),

        NumberSequenceKeypoint.new(
            0.5,
            0.80
        ),

        NumberSequenceKeypoint.new(
            1,
            0.35
        ),
    })

            Sakura.Transparency =
                NumberSequence.new({

                    NumberSequenceKeypoint.new(
                        0,
                        0.12
                    ),

                    NumberSequenceKeypoint.new(
                        0.75,
                        0.2
                    ),

                    NumberSequenceKeypoint.new(
                        1,
                        1
                    ),
                })

            Sakura.Color =
                ColorSequence.new({

                    ColorSequenceKeypoint.new(
                        0,
                        Color3.fromRGB(
                            255,
                            185,
                            210
                        )
                    ),

                    ColorSequenceKeypoint.new(
                        0.5,
                        Color3.fromRGB(
                            255,
                            215,
                            228
                        )
                    ),

                    ColorSequenceKeypoint.new(
                        1,
                        Color3.fromRGB(
                            245,
                            160,
                            195
                        )
                    ),
                })

            Sakura.Rotation =
                NumberRange.new(
                    0,
                    360
                )

            Sakura.RotSpeed =
                NumberRange.new(
                    -90,
                    90
                )

            Sakura.Drag =
                1.5

            WeatherColor.Enabled =
                true

            WeatherColor.Brightness =
                0.025

            WeatherColor.Contrast =
                0.06

            WeatherColor.Saturation =
                0.12

            WeatherColor.TintColor =
                Color3.fromRGB(
                    255,
                    225,
                    235
                )

            return Root
        end

        --------------------------------------------------------
        -- THUNDERSTORM
        --------------------------------------------------------

        local function CreateThunder()

            local Root =
                CreateRain()

            WeatherColor.Enabled =
                true

            WeatherColor.Brightness =
                -0.12

            WeatherColor.Contrast =
                0.2

            WeatherColor.Saturation =
                -0.45

            WeatherColor.TintColor =
                Color3.fromRGB(
                    170,
                    185,
                    220
                )

            return Root
        end

        --------------------------------------------------------
        -- APPLY WEATHER
        --------------------------------------------------------

        CTX.ApplyWeather =
            function()

                CTX.ClearWeather()

                local Mode =
                    Library.Options.WeatherMode
                    and
                    Library.Options.WeatherMode.Value
                    or
                    "关闭"

                if Mode == "关闭" then

    ------------------------------------------------
    -- 清除天气后重新加载用户原来的环境设置
    ------------------------------------------------

    CTX.WeatherFlash =
        false

    if CTX.ApplyWorldSettings then

        pcall(
            CTX.ApplyWorldSettings
        )
    end

    return
end

                ------------------------------------------------
                -- 自动启用原来的环境模块
                ------------------------------------------------

                if
                    Library.Toggles.WorldEnabled
                    and
                    not Library.Toggles.WorldEnabled.Value
                then

                    pcall(
                        function()

                            Library.Toggles.WorldEnabled:
                                SetValue(
                                    true
                                )
                        end
                    )
                end

                ------------------------------------------------
                -- CREATE
                ------------------------------------------------

                if Mode == "下雨" then

                    CreateRain()

                elseif Mode == "下雪" then

                    CreateSnow()

                elseif Mode == "雷暴" then

                    CreateThunder()

                elseif Mode == "樱花" then

                    CreateSakura()
                end

                ------------------------------------------------
                -- 刷新原来的环境函数
                ------------------------------------------------

                if CTX.ApplyWorldSettings then

                    pcall(
                        CTX.ApplyWorldSettings
                    )
                end
            end

        --------------------------------------------------------
        -- FOLLOW CAMERA
        --------------------------------------------------------

        RunService.RenderStepped:
            Connect(
                function()

                    if
                        CTX.Unloaded
                        or
                        Library.Unloaded
                    then

                        return
                    end

                    local Camera =
                        workspace.CurrentCamera

                    if not Camera then
                        return
                    end

                    for _,
                        Object
                    in ipairs(
                        CTX.WeatherObjects
                    ) do

                        if
                            Object
                            and
                            Object:IsA(
                                "BasePart"
                            )
                            and
                            Object.Parent
                        then

                            Object.CFrame =
                                CFrame.new(
                                    Camera.CFrame.Position
                                    +
                                    Vector3.new(
                                        0,
                                        35,
                                        0
                                    )
                                )
                        end
                    end
                end
            )

        --------------------------------------------------------
        -- THUNDER LOOP
        --------------------------------------------------------

        task.spawn(
            function()

                local RandomGenerator =
                    Random.new()

                while
                    not CTX.Unloaded
                    and
                    not Library.Unloaded
                do

                    task.wait(
                        RandomGenerator:
                            NextNumber(
                                3.5,
                                8
                            )
                    )

                    local Mode =
                        Library.Options.WeatherMode
                        and
                        Library.Options.WeatherMode.Value
                        or
                        "关闭"

                    if Mode == "雷暴" then

                        ------------------------------------------------
                        -- FIRST FLASH
                        ------------------------------------------------

                        CTX.WeatherFlash =
                            true

                        if CTX.ApplyWorldSettings then

                            pcall(
                                CTX.ApplyWorldSettings
                            )
                        end

                        WeatherColor.Brightness =
                            0.32

                        task.wait(
                            0.07
                        )

                        ------------------------------------------------
                        -- DARK
                        ------------------------------------------------

                        CTX.WeatherFlash =
                            false

                        WeatherColor.Brightness =
                            -0.12

                        if CTX.ApplyWorldSettings then

                            pcall(
                                CTX.ApplyWorldSettings
                            )
                        end

                        ------------------------------------------------
                        -- SOMETIMES SECOND FLASH
                        ------------------------------------------------

                        if
                            RandomGenerator:
                                NextNumber()
                            >
                            0.45
                        then

                            task.wait(
                                0.08
                            )

                            CTX.WeatherFlash =
                                true

                            WeatherColor.Brightness =
                                0.22

                            if CTX.ApplyWorldSettings then

                                pcall(
                                    CTX.ApplyWorldSettings
                                )
                            end

                            task.wait(
                                0.055
                            )

                            CTX.WeatherFlash =
                                false

                            WeatherColor.Brightness =
                                -0.12

                            if CTX.ApplyWorldSettings then

                                pcall(
                                    CTX.ApplyWorldSettings
                                )
                            end
                        end
                    end
                end
            end
        )

        --------------------------------------------------------
        -- DROPDOWN
        --------------------------------------------------------

        if
            Library.Options.WeatherMode
        then

            Library.Options.WeatherMode:
    OnChanged(
        function()

            local Success,
                ErrorMessage =
                pcall(
                    CTX.ApplyWeather
                )

            if not Success then

                warn(
                    "[CART3R WEATHER ERROR] "
                    ..
                    tostring(
                        ErrorMessage
                    )
                )

                if CTX.Notify then

                    CTX.Notify(
                        "天气错误",
                        tostring(
                            ErrorMessage
                        ),
                        "triangle-alert",
                        6
                    )
                end
            end
        end
    )
        end

        print(
            "[CART3R] Weather runtime ready"
        )
    end
)

--============================================================
-- ENTERTAINMENT / EDO TENSEI
-- 客户端秽土转生
--============================================================

CART3R_Module(
    "ENTERTAINMENT EDO TENSEI",

    function()

        local Players =
            CTX.Players

        local TweenService =
            CTX.TweenService

        local LocalPlayer =
            CTX.LocalPlayer

        --------------------------------------------------------
        -- ASSETS
        --------------------------------------------------------

        -- 棺材优先使用 Black Magic Coffin
        -- 如果执行器无法加载，则自动尝试后面的备用素材
        --------------------------------------------------------
        -- EDO TENSEI ASSETS
        --------------------------------------------------------

        -- 不再使用普通西式 Coffin。
        -- 运行时只从 Creator Store 搜索火影 / Edo Tensei 棺材。
        local EDO_COFFIN_SEARCHES = {
            "edo tensei coffin",
            "naruto edo tensei coffin",
            "edo tensei",
            "reanimation coffin",
        }

        -- 仍然使用现成烟雾素材，
        -- 但下面 SpawnSmoke 会强制缩小粒子量。
        local SMOKE_ASSETS = {
            113520122885639,
            12778766895,
        }

        --------------------------------------------------------
        -- R6 / R15 ANIMATIONS
        --------------------------------------------------------

        local R6_WALK =
            "rbxassetid://180426354"

        local R15_WALK =
            "rbxassetid://507777826"

        local R6_IDLE_ANIMATIONS = {
            "rbxassetid://180435571",
            "rbxassetid://180435792",
        }

        local R15_IDLE_ANIMATIONS = {
            "rbxassetid://507766666",
            "rbxassetid://507766951",
        }

        --------------------------------------------------------
        -- STATE
        --------------------------------------------------------

        CTX.EdoTenseiState = {
    Active = false,
    Folder = nil,
    Friends = {},
    Coffins = {},
    Summons = {},
    Generation = 0,

    RestoreCasterPose = nil,
}

        --------------------------------------------------------
        -- REMOVE SCRIPTS FROM EXTERNAL ASSETS
        --------------------------------------------------------

        local function SanitizeAsset(Object)

            if not Object then
                return
            end

            for _, Descendant in ipairs(
                Object:GetDescendants()
            ) do

                if
                    Descendant:IsA("Script")
                    or
                    Descendant:IsA("LocalScript")
                    or
                    Descendant:IsA("ModuleScript")
                then

                    pcall(
                        function()
                            Descendant:Destroy()
                        end
                    )
                end
            end
        end

        --------------------------------------------------------
        -- CONVERT TO MODEL
        --------------------------------------------------------

        local function NormalizeModel(Object)

            if not Object then
                return nil
            end

            if Object:IsA("Model") then
                return Object
            end

            if Object:IsA("BasePart") then

                local Model =
                    Instance.new("Model")

                Model.Name =
                    "CART3R_EdoAsset"

                Object.Parent =
                    Model

                return Model
            end

            local Model =
                Instance.new("Model")

            Model.Name =
                "CART3R_EdoAsset"

            for _, Child in ipairs(
                Object:GetChildren()
            ) do

                Child.Parent =
                    Model
            end

            Object:Destroy()

            return Model
        end

        --------------------------------------------------------
        -- LOAD CREATOR STORE ASSET
        --------------------------------------------------------

        local function LoadAssetFromList(AssetList)

            for _, AssetId in ipairs(
                AssetList
            ) do

                local Success,
                    Result =
                    pcall(
                        function()

                            return game:GetObjects(
                                "rbxassetid://"
                                ..
                                tostring(
                                    AssetId
                                )
                            )

                        end
                    )

                if
                    Success
                    and
                    type(Result) == "table"
                    and
                    Result[1]
                then

                    local Object =
                        Result[1]

                    SanitizeAsset(
                        Object
                    )

                    local Model =
                        NormalizeModel(
                            Object
                        )

                    if Model then

                        Model:SetAttribute(
                            "CART3RAssetId",
                            AssetId
                        )

                        return Model
                    end
                end
            end

            return nil
        end

--------------------------------------------------------
        -- SEARCH REAL EDO TENSEI COFFIN
        --------------------------------------------------------

        local function SearchEdoCoffinTemplate()

            local HttpService =
                game:GetService(
                    "HttpService"
                )

            local Candidates =
                {}

            local Seen =
                {}

            ----------------------------------------------------
            -- 从返回 JSON 里递归找资产
            ----------------------------------------------------

            local function CollectAssets(Value)

                if type(Value) ~= "table" then
                    return
                end

                local AssetId =
                    tonumber(
                        Value.id
                        or
                        Value.assetId
                    )

                local Name =
                    tostring(
                        Value.name
                        or
                        ""
                    )

                if
                    AssetId
                    and
                    Name ~= ""
                    and
                    not Seen[AssetId]
                then

                    Seen[AssetId] =
                        true

                    local Lower =
                        string.lower(
                            Name
                        )

                    local Score =
                        0

                    if
                        string.find(
                            Lower,
                            "edo",
                            1,
                            true
                        )
                    then
                        Score += 30
                    end

                    if
                        string.find(
                            Lower,
                            "tensei",
                            1,
                            true
                        )
                    then
                        Score += 30
                    end

                    if
                        string.find(
                            Lower,
                            "coffin",
                            1,
                            true
                        )
                    then
                        Score += 40
                    end

                    if
                        string.find(
                            Lower,
                            "naruto",
                            1,
                            true
                        )
                    then
                        Score += 20
                    end

                    if
                        string.find(
                            Lower,
                            "reanimation",
                            1,
                            true
                        )
                    then
                        Score += 15
                    end

                    ------------------------------------------------
                    -- 至少必须跟 Edo/Naruto/Coffin 有明显关系
                    ------------------------------------------------

                    if Score >= 40 then

                        table.insert(
                            Candidates,

                            {
                                Id =
                                    AssetId,

                                Name =
                                    Name,

                                Score =
                                    Score,
                            }
                        )
                    end
                end

                for _, Child in pairs(
                    Value
                ) do

                    if
                        type(Child)
                        ==
                        "table"
                    then

                        CollectAssets(
                            Child
                        )
                    end
                end
            end

            ----------------------------------------------------
            -- 官方 Creator Store 搜索
            ----------------------------------------------------

            for _, Query in ipairs(
                EDO_COFFIN_SEARCHES
            ) do

                local URL =
                    "https://apis.roblox.com/"
                    ..
                    "toolbox-service/v2/assets:search"
                    ..
                    "?searchCategoryType=Model"
                    ..
                    "&query="
                    ..
                    HttpService:
                        UrlEncode(
                            Query
                        )
                    ..
                    "&maxPageSize=30"
                    ..
                    "&sortCategory=Relevance"

                local Success,
                    Body =
                    pcall(
                        function()

                            return game:
                                HttpGet(
                                    URL
                                )
                        end
                    )

                if
                    Success
                    and
                    type(Body)
                    ==
                    "string"
                then

                    local DecodeSuccess,
                        Data =
                        pcall(
                            function()

                                return HttpService:
                                    JSONDecode(
                                        Body
                                    )
                            end
                        )

                    if
                        DecodeSuccess
                        and
                        Data
                    then

                        CollectAssets(
                            Data
                        )
                    end
                end
            end

            ----------------------------------------------------
            -- 最相关的排前面
            ----------------------------------------------------

            table.sort(
                Candidates,

                function(A, B)

                    return
                        A.Score
                        >
                        B.Score
                end
            )

            ----------------------------------------------------
            -- 一个个尝试加载
            ----------------------------------------------------

            for _, Candidate in ipairs(
                Candidates
            ) do

                local Success,
                    Result =
                    pcall(
                        function()

                            return game:
                                GetObjects(
                                    "rbxassetid://"
                                    ..
                                    tostring(
                                        Candidate.Id
                                    )
                                )
                        end
                    )

                if
                    Success
                    and
                    type(Result)
                    ==
                    "table"
                    and
                    Result[1]
                then

                    local Object =
                        Result[1]

                    SanitizeAsset(
                        Object
                    )

                    local Model =
                        NormalizeModel(
                            Object
                        )

                    if Model then

                        local PartCount =
                            0

                        for _, Descendant in ipairs(
                            Model:
                                GetDescendants()
                        ) do

                            if
                                Descendant:
                                    IsA(
                                        "BasePart"
                                    )
                            then

                                PartCount +=
                                    1
                            end
                        end

                        ------------------------------------------------
                        -- 至少得是一个真正有结构的模型
                        ------------------------------------------------

                        if PartCount >= 2 then

                            Model.Name =
                                "CART3R_EdoTenseiCoffin"

                            Model:
                                SetAttribute(
                                    "CART3RAssetId",
                                    Candidate.Id
                                )

                            Model:
                                SetAttribute(
                                    "CART3RAssetName",
                                    Candidate.Name
                                )

                            print(
                                "[CART3R EDO] coffin:",
                                Candidate.Name,
                                Candidate.Id
                            )

                            return Model
                        end

                        Model:
                            Destroy()
                    end
                end
            end

            return nil
        end

        --------------------------------------------------------
        -- PREPARE VISUAL MODEL
        --------------------------------------------------------

        local function PrepareVisualModel(Model)

            if not Model then
                return
            end

            for _, Object in ipairs(
                Model:GetDescendants()
            ) do

                if Object:IsA("BasePart") then

                    Object.Anchored =
                        true

                    Object.CanCollide =
                        false

                    Object.CanTouch =
                        false

                    Object.CanQuery =
                        false
                end
            end
        end

        --------------------------------------------------------
        -- MODEL TWEEN
        --------------------------------------------------------

        local function TweenModel(
            Model,
            Target,
            Time,
            Style,
            Direction
        )

            if
                not Model
                or
                not Model.Parent
            then
                return
            end

            local Value =
                Instance.new(
                    "CFrameValue"
                )

            Value.Value =
                Model:GetPivot()

            local Connection

            Connection =
                Value:
                    GetPropertyChangedSignal(
                        "Value"
                    ):
                    Connect(
                        function()

                            if
                                Model
                                and
                                Model.Parent
                            then

                                pcall(
                                    function()

                                        Model:
                                            PivotTo(
                                                Value.Value
                                            )
                                    end
                                )
                            end
                        end
                    )

            local Tween =
                TweenService:
                    Create(
                        Value,

                        TweenInfo.new(
                            Time or 1,
                            Style
                                or
                                Enum.EasingStyle.Quint,
                            Direction
                                or
                                Enum.EasingDirection.Out
                        ),

                        {
                            Value =
                                Target
                        }
                    )

            Tween:Play()

            Tween.Completed:
                Connect(
                    function()

                        if Connection then
                            Connection:
                                Disconnect()
                        end

                        Value:
                            Destroy()
                    end
                )

            return Tween
        end

        --------------------------------------------------------
        -- SCALE COFFIN
        --------------------------------------------------------

        local function ScaleCoffin(Model)

            if not Model then
                return
            end

            local Success,
                Size =
                pcall(
                    function()

                        return
                            Model:
                                GetExtentsSize()
                    end
                )

            if not Success then
                return
            end

            local Largest =
                math.max(
                    Size.X,
                    Size.Y,
                    Size.Z
                )

            if Largest <= 0 then
                return
            end

            local TargetSize =
                7.5

            local Scale =
                TargetSize
                /
                Largest

            Scale =
                math.clamp(
                    Scale,
                    0.15,
                    5
                )

            pcall(
                function()

                    Model:
                        ScaleTo(
                            Scale
                        )
                end
            )
        end

        --------------------------------------------------------
        -- SMOKE
        --------------------------------------------------------

        --------------------------------------------------------
        -- SMALL SUMMONING SMOKE
        --------------------------------------------------------

        local function SpawnSmoke(
            Template,
            Position
        )

            if
                not Template
                or
                not CTX.EdoTenseiState.Folder
            then
                return
            end

            local Smoke =
                Template:
                    Clone()

            Smoke.Name =
                "EdoSmallSmoke"

            Smoke.Parent =
                CTX.EdoTenseiState.Folder

            PrepareVisualModel(
                Smoke
            )

            pcall(
                function()

                    Smoke:
                        PivotTo(
                            Position
                        )
                end
            )

            ----------------------------------------------------
            -- 只 Emit 一次
            -- 不再 Enabled 两秒
            ----------------------------------------------------

            for _, Object in ipairs(
                Smoke:
                    GetDescendants()
            ) do

                if
                    Object:IsA(
                        "ParticleEmitter"
                    )
                then

                    Object.Enabled =
                        false

                    ------------------------------------------------
                    -- 缩小速度
                    ------------------------------------------------

                    local OldSpeed =
                        Object.Speed

                    Object.Speed =
                        NumberRange.new(
                            OldSpeed.Min
                            *
                            0.45,

                            OldSpeed.Max
                            *
                            0.45
                        )

                    ------------------------------------------------
                    -- 缩小粒子尺寸
                    ------------------------------------------------

                    local Keys =
                        {}

                    for _, Key in ipairs(
                        Object.Size.Keypoints
                    ) do

                        table.insert(
                            Keys,

                            NumberSequenceKeypoint.new(
                                Key.Time,
                                Key.Value
                                *
                                0.55,
                                Key.Envelope
                                *
                                0.55
                            )
                        )
                    end

                    Object.Size =
                        NumberSequence.new(
                            Keys
                        )

                    ------------------------------------------------
                    -- 一次喷少量
                    ------------------------------------------------

                    pcall(
                        function()

                            Object:
                                Emit(
                                    math.random(
                                        5,
                                        8
                                    )
                                )
                        end
                    )
                end
            end

            task.delay(
                3,

                function()

                    if
                        Smoke
                        and
                        Smoke.Parent
                    then

                        Smoke:
                            Destroy()
                    end
                end
            )
        end

        --------------------------------------------------------
        -- GET FRIENDS
        --------------------------------------------------------

        local function GetRandomFriends()

            local Friends =
                {}

            local Success,
                Pages =
                pcall(
                    function()

                        return Players:
                            GetFriendsAsync(
                                LocalPlayer.UserId
                            )
                    end
                )

            if
                not Success
                or
                not Pages
            then

                return Friends
            end

            repeat

                local Current =
                    Pages:
                        GetCurrentPage()

                for _, Friend in ipairs(
                    Current
                ) do

                    if
                        Friend.Id
                        and
                        tonumber(
                            Friend.Id
                        )
                    then

                        table.insert(
                            Friends,

                            {
                                UserId =
                                    tonumber(
                                        Friend.Id
                                    ),

                                Username =
                                    Friend.Username
                                    or
                                    Friend.DisplayName
                                    or
                                    "Friend",

                                DisplayName =
                                    Friend.DisplayName
                                    or
                                    Friend.Username
                                    or
                                    "Friend",
                            }
                        )
                    end
                end

                if
                    Pages.IsFinished
                    or
                    #Friends >= 80
                then
                    break
                end

                local AdvanceSuccess =
                    pcall(
                        function()

                            Pages:
                                AdvanceToNextPageAsync()
                        end
                    )

                if not AdvanceSuccess then
                    break
                end

            until false

            ----------------------------------------------------
            -- SHUFFLE
            ----------------------------------------------------

            for Index =
                #Friends,
                2,
                -1
            do

                local RandomIndex =
                    math.random(
                        1,
                        Index
                    )

                Friends[Index],
                Friends[RandomIndex] =
                    Friends[RandomIndex],
                    Friends[Index]
            end

            local Result =
                {}

            for Index =
                1,
                math.min(
                    4,
                    #Friends
                )
            do

                table.insert(
                    Result,
                    Friends[Index]
                )
            end

            return Result
        end

        --------------------------------------------------------
        -- CREATE FRIEND AVATAR
        --------------------------------------------------------

        --------------------------------------------------------
        -- CREATE REAL FRIEND AVATAR
        --------------------------------------------------------

        local function CreateFriendAvatar(
            Friend
        )

            local Character

            ----------------------------------------------------
            -- 直接使用好友真实 Avatar
            -- 自动保留 R6 / R15
            ----------------------------------------------------

            local Success =
                pcall(
                    function()

                        Character =
                            Players:
                                CreateHumanoidModelFromUserIdAsync(
                                    Friend.UserId
                                )
                    end
                )

            if
                not Success
                or
                not Character
            then

                warn(
                    "[CART3R EDO] "
                    ..
                    "Avatar load failed:",
                    Friend.UserId
                )

                return nil
            end

            Character.Name =
                "Edo_"
                ..
                tostring(
                    Friend.Username
                )

            ----------------------------------------------------
            -- 清理生成模型自带脚本
            ----------------------------------------------------

            for _, Object in ipairs(
                Character:
                    GetDescendants()
            ) do

                if
                    Object:IsA("Script")
                    or
                    Object:IsA(
                        "LocalScript"
                    )
                then

                    Object:
                        Destroy()

                elseif
                    Object:IsA(
                        "BasePart"
                    )
                then

                    ------------------------------------------------
                    -- 重点：
                    -- 不再 Anchored 全身！
                    ------------------------------------------------

                    Object.Anchored =
                        false

                    Object.CanCollide =
                        false

                    Object.CanTouch =
                        false

                    Object.CanQuery =
                        false

                    Object.Massless =
                        true
                end
            end

            local Root =
                Character:
                    FindFirstChild(
                        "HumanoidRootPart"
                    )

            if Root then

                ------------------------------------------------
                -- 只固定 Root
                -- 手腿仍然允许 Animator 动
                ------------------------------------------------

                Root.Anchored =
                    true

                Root.Massless =
                    false
            end

            local Humanoid =
                Character:
                    FindFirstChildOfClass(
                        "Humanoid"
                    )

            if Humanoid then

                Humanoid.DisplayDistanceType =
                    Enum.HumanoidDisplayDistanceType.None

                Humanoid.AutoRotate =
                    false
            end

            return Character
        end

        --------------------------------------------------------
        -- RIG DETECTION
        --------------------------------------------------------

        local function IsR6Character(
            Character
        )

            if not Character then
                return false
            end

            ----------------------------------------------------
            -- 不完全相信 Humanoid.RigType。
            -- 直接根据身体结构判断。
            ----------------------------------------------------

            return
                Character:
                    FindFirstChild(
                        "Torso"
                    )
                ~= nil
                and
                Character:
                    FindFirstChild(
                        "UpperTorso"
                    )
                ==
                nil
        end

        --------------------------------------------------------
        -- RANDOM IDLE
        --------------------------------------------------------

        local function PlayRandomIdle(
            Character
        )

            if not Character then
                return
            end

            local Humanoid =
                Character:
                    FindFirstChildOfClass(
                        "Humanoid"
                    )

            if not Humanoid then
                return
            end

            local Animator =
                Humanoid:
                    FindFirstChildOfClass(
                        "Animator"
                    )

            if not Animator then

                Animator =
                    Instance.new(
                        "Animator"
                    )

                Animator.Parent =
                    Humanoid
            end

            ----------------------------------------------------
            -- 停掉 Movement 动作
            ----------------------------------------------------

            for _, Track in ipairs(
                Animator:
                    GetPlayingAnimationTracks()
            ) do

                if
                    Track.Priority
                    ==
                    Enum.AnimationPriority.Movement
                then

                    pcall(
                        function()

                            Track:
                                Stop(
                                    0.15
                                )
                        end
                    )
                end
            end

            local List

            if
                IsR6Character(
                    Character
                )
            then

                List =
                    R6_IDLE_ANIMATIONS
            else

                List =
                    R15_IDLE_ANIMATIONS
            end

            local Animation =
                Instance.new(
                    "Animation"
                )

            Animation.AnimationId =
                List[
                    math.random(
                        1,
                        #List
                    )
                ]

            local Success,
                Track =
                pcall(
                    function()

                        return Animator:
                            LoadAnimation(
                                Animation
                            )
                    end
                )

            if
                Success
                and
                Track
            then

                Track.Priority =
                    Enum.AnimationPriority.Idle

                Track.Looped =
                    true

                Track:
                    Play(
                        0.2
                    )

                Character:
                    SetAttribute(
                        "CART3RIdleTrack",
                        true
                    )
            end

            task.delay(
                1,

                function()

                    Animation:
                        Destroy()
                end
            )
        end

        --------------------------------------------------------
        -- FIND BEST COFFIN DOOR
        --------------------------------------------------------

        local function FindBestCoffinDoor(
            Coffin
        )

            if not Coffin then
                return nil
            end

            local CoffinCF =
                Coffin:
                    GetPivot()

            local Candidates =
                {}

            for _, Part in ipairs(
                Coffin:
                    GetDescendants()
            ) do

                if
                    Part:IsA(
                        "BasePart"
                    )
                then

                    local Lower =
                        string.lower(
                            Part.Name
                        )

                    local Score =
                        0

                    ------------------------------------------------
                    -- 名称最高优先级
                    ------------------------------------------------

                    if
                        string.find(
                            Lower,
                            "door",
                            1,
                            true
                        )
                    then
                        Score += 200
                    end

                    if
                        string.find(
                            Lower,
                            "lid",
                            1,
                            true
                        )
                    then
                        Score += 180
                    end

                    if
                        string.find(
                            Lower,
                            "cover",
                            1,
                            true
                        )
                    then
                        Score += 160
                    end

                    if
                        string.find(
                            Lower,
                            "front",
                            1,
                            true
                        )
                    then
                        Score += 120
                    end

                    ------------------------------------------------
                    -- 几何分析
                    ------------------------------------------------

                    local Size =
                        Part.Size

                    local Thin =
                        math.min(
                            Size.X,
                            Size.Y,
                            Size.Z
                        )

                    local Big =
                        math.max(
                            Size.X,
                            Size.Y,
                            Size.Z
                        )

                    local Ratio =
                        Big
                        /
                        math.max(
                            Thin,
                            0.01
                        )

                    if Ratio >= 2.5 then
                        Score += 30
                    end

                    local LocalPos =
                        CoffinCF:
                            PointToObjectSpace(
                                Part.Position
                            )

                    Score +=
                        LocalPos.Magnitude
                        *
                        0.5

                    if Score > 20 then

                        table.insert(
                            Candidates,

                            {
                                Part =
                                    Part,

                                Score =
                                    Score,
                            }
                        )
                    end
                end
            end

            table.sort(
                Candidates,

                function(A, B)

                    return
                        A.Score
                        >
                        B.Score
                end
            )

            if Candidates[1] then
                return Candidates[1].Part
            end

            return nil
        end

        --------------------------------------------------------
        -- FACE COFFIN DOOR TOWARD PLAYER
        --------------------------------------------------------

        local function FaceCoffinDoorToward(
            Coffin,
            TargetDirection
        )

            local Door =
                FindBestCoffinDoor(
                    Coffin
                )

            if
                not Door
                or
                TargetDirection.Magnitude
                <
                0.01
            then
                return
            end

            TargetDirection =
                Vector3.new(
                    TargetDirection.X,
                    0,
                    TargetDirection.Z
                )

            if
                TargetDirection.Magnitude
                <
                0.01
            then
                return
            end

            TargetDirection =
                TargetDirection.Unit

            local Original =
                Coffin:
                    GetPivot()

            local LocalDoorPosition =
                Original:
                    PointToObjectSpace(
                        Door.Position
                    )

            ----------------------------------------------------
            -- 四个方向分别试一次
            ----------------------------------------------------

            local BestCF =
                Original

            local BestScore =
                -math.huge

            for _, Angle in ipairs({
                0,
                90,
                180,
                270,
            }) do

                local Candidate =
                    Original
                    *
                    CFrame.Angles(
                        0,
                        math.rad(
                            Angle
                        ),
                        0
                    )

                local DoorWorld =
                    Candidate:
                        PointToWorldSpace(
                            LocalDoorPosition
                        )

                local Dir =
                    DoorWorld
                    -
                    Candidate.Position

                Dir =
                    Vector3.new(
                        Dir.X,
                        0,
                        Dir.Z
                    )

                if Dir.Magnitude > 0.01 then

                    local Score =
                        Dir.Unit:
                            Dot(
                                TargetDirection
                            )

                    if Score > BestScore then

                        BestScore =
                            Score

                        BestCF =
                            Candidate
                    end
                end
            end

            Coffin:
                PivotTo(
                    BestCF
                )
        end

        --------------------------------------------------------
        -- DETACH DOOR
        --------------------------------------------------------

        local function DetachCoffinDoor(
            Coffin,
            Door
        )

            for _, Joint in ipairs(
                Coffin:
                    GetDescendants()
            ) do

                if
                    Joint:IsA(
                        "WeldConstraint"
                    )
                    or
                    Joint:IsA("Weld")
                    or
                    Joint:IsA(
                        "ManualWeld"
                    )
                    or
                    Joint:IsA(
                        "Motor6D"
                    )
                then

                    if
                        Joint.Part0 == Door
                        or
                        Joint.Part1 == Door
                    then

                        pcall(
                            function()

                                Joint:
                                    Destroy()
                            end
                        )
                    end
                end
            end
        end

        --------------------------------------------------------
        -- BLAST DOOR
        --------------------------------------------------------

        local function BlastCoffinDoor(
            Coffin,
            Direction
        )

            local Door =
                FindBestCoffinDoor(
                    Coffin
                )

            if not Door then

                warn(
                    "[CART3R EDO] "
                    ..
                    "No independent coffin door"
                )

                return
            end

            DetachCoffinDoor(
                Coffin,
                Door
            )

            Door.Anchored =
                false

            Door.CanCollide =
                false

            Door.CanTouch =
                false

            Door.CanQuery =
                false

            if
                Direction.Magnitude
                <
                0.01
            then

                Direction =
                    Vector3.new(
                        0,
                        0,
                        -1
                    )
            end

            Direction =
                Direction.Unit

            ----------------------------------------------------
            -- 下一帧再施加速度，
            -- 给 Weld 销毁一个物理帧。
            ----------------------------------------------------

            task.defer(
                function()

                    if
                        not Door
                        or
                        not Door.Parent
                    then
                        return
                    end

                    Door.AssemblyLinearVelocity =
                        Direction
                        *
                        math.random(
                            50,
                            62
                        )
                        +
                        Vector3.new(
                            math.random(
                                -4,
                                4
                            ),
                            math.random(
                                20,
                                28
                            ),
                            math.random(
                                -3,
                                3
                            )
                        )

                    Door.AssemblyAngularVelocity =
                        Vector3.new(
                            math.random(
                                -16,
                                16
                            ),
                            math.random(
                                -13,
                                13
                            ),
                            math.random(
                                -18,
                                18
                            )
                        )
                end
            )

            task.delay(
                5,

                function()

                    if
                        Door
                        and
                        Door.Parent
                    then

                        Door:
                            Destroy()
                    end
                end
            )
        end

        --------------------------------------------------------
        -- CLEANUP
        --------------------------------------------------------

        CTX.ClearEdoTensei =
            function()
            
            if
    CTX.EdoTenseiState.RestoreCasterPose
then

    pcall(
        CTX.EdoTenseiState.RestoreCasterPose
    )

    CTX.EdoTenseiState.RestoreCasterPose =
        nil
end

                CTX.EdoTenseiState.Generation +=
                    1

                CTX.EdoTenseiState.Active =
                    false

                if
                    CTX.EdoTenseiState.Folder
                then

                    pcall(
                        function()

                            CTX.EdoTenseiState.Folder:
                                Destroy()
                        end
                    )
                end

                CTX.EdoTenseiState.Folder =
                    nil

                CTX.EdoTenseiState.Coffins =
                    {}

                CTX.EdoTenseiState.Summons =
                    {}

                CTX.EdoTenseiState.Friends =
                    {}
            end

--------------------------------------------------------
        -- CASTER SUMMONING POSE
        -- 下蹲 + 单手按地召唤动作
        --------------------------------------------------------

        --------------------------------------------------------
        -- CASTER SUMMONING POSE
        -- R6/R15 下蹲单手拍地
        --------------------------------------------------------

        --------------------------------------------------------
        -- CASTER EDO POSE
        -- R6 / R15 独立检测
        --------------------------------------------------------

        local function PlayEdoCasterPose(
            Character
        )

            if not Character then
                return function() end
            end

            local Humanoid =
                Character:
                    FindFirstChildOfClass(
                        "Humanoid"
                    )

            local Root =
                Character:
                    FindFirstChild(
                        "HumanoidRootPart"
                    )

            if
                not Humanoid
                or
                not Root
            then

                return function() end
            end

            local RunService =
                game:GetService(
                    "RunService"
                )

            ----------------------------------------------------
            -- 重点：
            -- 不完全依赖 Humanoid.RigType
            ----------------------------------------------------

            local R6 =
                Character:
                    FindFirstChild(
                        "Torso"
                    )
                ~= nil
                and
                Character:
                    FindFirstChild(
                        "UpperTorso"
                    )
                ==
                nil

            ----------------------------------------------------
            -- 状态备份
            ----------------------------------------------------

            local OldAnchored =
                Root.Anchored

            local OldAutoRotate =
                Humanoid.AutoRotate

            local OldWalkSpeed =
                Humanoid.WalkSpeed

            local OldJumpPower =
                Humanoid.JumpPower

            local OldJumpHeight =
                Humanoid.JumpHeight

            ----------------------------------------------------
            -- 停止默认动画
            ----------------------------------------------------

            local Animate =
                Character:
                    FindFirstChild(
                        "Animate"
                    )

            local AnimateDisabled

            if Animate then

                pcall(
                    function()

                        AnimateDisabled =
                            Animate.Disabled

                        Animate.Disabled =
                            true
                    end
                )
            end

            local Animator =
                Humanoid:
                    FindFirstChildOfClass(
                        "Animator"
                    )

            if Animator then

                for _, Track in ipairs(
                    Animator:
                        GetPlayingAnimationTracks()
                ) do

                    pcall(
                        function()

                            Track:
                                Stop(
                                    0.05
                                )
                        end
                    )
                end
            end

            Root.Anchored =
                true

            Humanoid.AutoRotate =
                false

            Humanoid.WalkSpeed =
                0

            pcall(
                function()

                    Humanoid.JumpPower =
                        0

                    Humanoid.JumpHeight =
                        0
                end
            )

            ----------------------------------------------------
            -- MOTOR TABLE
            ----------------------------------------------------

            local Motors =
                {}

            for _, Object in ipairs(
                Character:
                    GetDescendants()
            ) do

                if
                    Object:IsA(
                        "Motor6D"
                    )
                then

                    Motors[
                        Object.Name
                    ] =
                        Object
                end
            end

            local OriginalC0 =
                {}

            local OriginalTransform =
                {}

            for _, Motor in pairs(
                Motors
            ) do

                OriginalC0[
                    Motor
                ] =
                    Motor.C0

                OriginalTransform[
                    Motor
                ] =
                    Motor.Transform
            end

            local HoldTargets =
                {}

            ----------------------------------------------------
            -- R6
            ----------------------------------------------------

            if R6 then

                local function SetTarget(
                    Name,
                    Offset
                )

                    local Motor =
                        Motors[
                            Name
                        ]

                    if
                        Motor
                        and
                        OriginalC0[
                            Motor
                        ]
                    then

                        HoldTargets[
                            Motor
                        ] =
                            OriginalC0[
                                Motor
                            ]
                            *
                            Offset
                    end
                end

                ------------------------------------------------
                -- 火影式低姿态
                ------------------------------------------------

                SetTarget(
                    "RootJoint",

                    CFrame.new(
                        0,
                        -1.05,
                        0.30
                    )
                    *
                    CFrame.Angles(
                        math.rad(-38),
                        math.rad(3),
                        math.rad(-5)
                    )
                )

                SetTarget(
                    "Right Hip",

                    CFrame.new(
                        0,
                        0.15,
                        0
                    )
                    *
                    CFrame.Angles(
                        math.rad(-78),
                        math.rad(-5),
                        math.rad(18)
                    )
                )

                SetTarget(
                    "Left Hip",

                    CFrame.Angles(
                        math.rad(-30),
                        math.rad(4),
                        math.rad(-20)
                    )
                )

                ------------------------------------------------
                -- 右手拍地
                ------------------------------------------------

                SetTarget(
                    "Right Shoulder",

                    CFrame.new(
                        0,
                        -0.10,
                        0
                    )
                    *
                    CFrame.Angles(
                        math.rad(-142),
                        math.rad(-8),
                        math.rad(27)
                    )
                )

                ------------------------------------------------
                -- 左手向后
                ------------------------------------------------

                SetTarget(
                    "Left Shoulder",

                    CFrame.Angles(
                        math.rad(28),
                        math.rad(-16),
                        math.rad(-50)
                    )
                )

                SetTarget(
                    "Neck",

                    CFrame.Angles(
                        math.rad(20),
                        0,
                        math.rad(3)
                    )
                )

                ------------------------------------------------
                -- Tween 进入姿态
                ------------------------------------------------

                for Motor, Target in pairs(
                    HoldTargets
                ) do

                    TweenService:
                        Create(
                            Motor,

                            TweenInfo.new(
                                0.28,
                                Enum.EasingStyle.Quart,
                                Enum.EasingDirection.Out
                            ),

                            {
                                C0 =
                                    Target
                            }
                        ):
                        Play()
                end

                task.wait(
                    0.30
                )

            else

                ------------------------------------------------
                -- R15
                ------------------------------------------------

                local Targets = {
                    Waist =
                        CFrame.new(
                            0,
                            -0.15,
                            0.25
                        )
                        *
                        CFrame.Angles(
                            math.rad(-48),
                            0,
                            math.rad(-5)
                        ),

                    RightHip =
                        CFrame.Angles(
                            math.rad(-68),
                            0,
                            math.rad(10)
                        ),

                    RightKnee =
                        CFrame.Angles(
                            math.rad(100),
                            0,
                            0
                        ),

                    LeftHip =
                        CFrame.Angles(
                            math.rad(-42),
                            0,
                            math.rad(-12)
                        ),

                    LeftKnee =
                        CFrame.Angles(
                            math.rad(78),
                            0,
                            0
                        ),

                    RightShoulder =
                        CFrame.Angles(
                            math.rad(-118),
                            math.rad(-8),
                            math.rad(25)
                        ),

                    RightElbow =
                        CFrame.Angles(
                            math.rad(-15),
                            0,
                            0
                        ),

                    RightWrist =
                        CFrame.Angles(
                            math.rad(70),
                            0,
                            0
                        ),

                    LeftShoulder =
                        CFrame.Angles(
                            math.rad(25),
                            0,
                            math.rad(-35)
                        ),

                    Neck =
                        CFrame.Angles(
                            math.rad(18),
                            0,
                            0
                        ),
                }

                for Name, Target in pairs(
                    Targets
                ) do

                    local Motor =
                        Motors[
                            Name
                        ]

                    if Motor then

                        HoldTargets[
                            Motor
                        ] =
                            Target

                        TweenService:
                            Create(
                                Motor,

                                TweenInfo.new(
                                    0.28,
                                    Enum.EasingStyle.Quart,
                                    Enum.EasingDirection.Out
                                ),

                                {
                                    Transform =
                                        Target
                                }
                            ):
                            Play()
                    end
                end

                task.wait(
                    0.30
                )
            end

            ----------------------------------------------------
            -- 每帧强制维持姿势
            --
            -- 这是这次专门修 R6
            -- "刚摆完马上被游戏动画覆盖" 的地方
            ----------------------------------------------------

            local HoldConnection

            HoldConnection =
                RunService.RenderStepped:
                    Connect(
                        function()

                            if
                                not Character
                                or
                                not Character.Parent
                            then
                                return
                            end

                            if R6 then

                                for Motor, Target in pairs(
                                    HoldTargets
                                ) do

                                    if
                                        Motor
                                        and
                                        Motor.Parent
                                    then

                                        Motor.C0 =
                                            Target
                                    end
                                end

                            else

                                for Motor, Target in pairs(
                                    HoldTargets
                                ) do

                                    if
                                        Motor
                                        and
                                        Motor.Parent
                                    then

                                        Motor.Transform =
                                            Target
                                    end
                                end
                            end
                        end
                    )

            ----------------------------------------------------
            -- 恢复函数
            ----------------------------------------------------

            local Restored =
                false

            return function()

                if Restored then
                    return
                end

                Restored =
                    true

                if HoldConnection then

                    HoldConnection:
                        Disconnect()

                    HoldConnection =
                        nil
                end

                if R6 then

                    for Motor, C0 in pairs(
                        OriginalC0
                    ) do

                        if
                            Motor
                            and
                            Motor.Parent
                        then

                            TweenService:
                                Create(
                                    Motor,

                                    TweenInfo.new(
                                        0.32,
                                        Enum.EasingStyle.Quart,
                                        Enum.EasingDirection.Out
                                    ),

                                    {
                                        C0 =
                                            C0
                                    }
                                ):
                                Play()
                        end
                    end

                else

                    for Motor, Transform in pairs(
                        OriginalTransform
                    ) do

                        if
                            Motor
                            and
                            Motor.Parent
                        then

                            TweenService:
                                Create(
                                    Motor,

                                    TweenInfo.new(
                                        0.32,
                                        Enum.EasingStyle.Quart,
                                        Enum.EasingDirection.Out
                                    ),

                                    {
                                        Transform =
                                            Transform
                                    }
                                ):
                                Play()
                        end
                    end
                end

                task.wait(
                    0.34
                )

                if
                    Root
                    and
                    Root.Parent
                then

                    Root.Anchored =
                        OldAnchored
                end

                if
                    Humanoid
                    and
                    Humanoid.Parent
                then

                    Humanoid.AutoRotate =
                        OldAutoRotate

                    Humanoid.WalkSpeed =
                        OldWalkSpeed

                    pcall(
                        function()

                            Humanoid.JumpPower =
                                OldJumpPower

                            Humanoid.JumpHeight =
                                OldJumpHeight
                        end
                    )
                end

                if Animate then

                    pcall(
                        function()

                            Animate.Disabled =
                                AnimateDisabled
                                or
                                false
                        end
                    )
                end
            end
        end

        --------------------------------------------------------
        -- SUMMON
        --------------------------------------------------------

        CTX.StartEdoTensei =
            function()

                if
                    CTX.EdoTenseiState.Active
                then

                    CTX.Notify(
                        "秽土转生",
                        "秽土转生已经发动",
                        "sparkles",
                        3
                    )

                    return
                end

                local Character =
                    LocalPlayer.Character

                local Root =
                    Character
                    and
                    Character:
                        FindFirstChild(
                            "HumanoidRootPart"
                        )

                if not Root then

                    CTX.Notify(
                        "秽土转生",
                        "找不到当前角色",
                        "triangle-alert",
                        4
                    )

                    return
                end

                CTX.EdoTenseiState.Active =
                    true

                CTX.EdoTenseiState.Generation +=
                    1

                local MyGeneration =
                    CTX.EdoTenseiState.Generation

                ------------------------------------------------
                -- FRIENDS
                ------------------------------------------------

                CTX.Notify(
                    "秽土转生",
                    "正在寻找祭品……",
                    "users",
                    2
                )

                local Friends =
                    GetRandomFriends()

                if #Friends == 0 then

                    CTX.EdoTenseiState.Active =
                        false

                    CTX.Notify(
                        "秽土转生",
                        "没有读取到可用好友",
                        "triangle-alert",
                        4
                    )

                    return
                end

                CTX.EdoTenseiState.Friends =
                    Friends

                ------------------------------------------------
                -- REAL EDO COFFIN
                ------------------------------------------------

                CTX.Notify(
                    "秽土转生",
                    "正在搜索秽土转生棺材……",
                    "search",
                    3
                )

                local CoffinTemplate =
                    SearchEdoCoffinTemplate()

                if not CoffinTemplate then

                    CTX.EdoTenseiState.Active =
                        false

                    CTX.Notify(
                        "秽土转生",
                        "没有找到可加载的火影秽土转生棺材模型",
                        "triangle-alert",
                        6
                    )

                    return
                end

                ScaleCoffin(
                    CoffinTemplate
                )

                PrepareVisualModel(
                    CoffinTemplate
                )

                ------------------------------------------------
                -- SMALL SMOKE
                ------------------------------------------------

                local SmokeTemplate =
                    LoadAssetFromList(
                        SMOKE_ASSETS
                    )

                if SmokeTemplate then

                    PrepareVisualModel(
                        SmokeTemplate
                    )
                end

                ------------------------------------------------
                -- FOLDER
                ------------------------------------------------

                local Folder =
                    Instance.new(
                        "Folder"
                    )

                Folder.Name =
                    "CART3R_EDO_TENSEI"

                Folder.Parent =
                    workspace

                CTX.EdoTenseiState.Folder =
                    Folder

                ------------------------------------------------
                -- CASTER HAND-ON-GROUND
                ------------------------------------------------

                local RestoreCasterPose =
                    PlayEdoCasterPose(
                        Character
                    )

                CTX.EdoTenseiState.RestoreCasterPose =
                    RestoreCasterPose

                ------------------------------------------------
                -- FORMATION
                ------------------------------------------------

                local Count =
                    math.min(
                        4,
                        #Friends
                    )

                local Spacing =
                    5.0

                local StartX =
                    -(
                        Count - 1
                    )
                    *
                    Spacing
                    /
                    2

                local BaseCF =
                    Root.CFrame
                    *
                    CFrame.new(
                        0,
                        0,
                        -11
                    )

                ------------------------------------------------
                -- COFFINS RISE
                ------------------------------------------------

                for Index =
                    1,
                    Count
                do

                    if
                        MyGeneration
                        ~=
                        CTX.EdoTenseiState.Generation
                    then
                        return
                    end

                    local X =
                        StartX
                        +
                        (
                            Index - 1
                        )
                        *
                        Spacing

                    local FinalCF =
                        BaseCF
                        *
                        CFrame.new(
                            X,
                            0,
                            0
                        )

                    local Coffin =
                        CoffinTemplate:
                            Clone()

                    Coffin.Name =
                        "EdoCoffin_"
                        ..
                        tostring(
                            Index
                        )

                    Coffin.Parent =
                        Folder

                    PrepareVisualModel(
                        Coffin
                    )

                    ------------------------------------------------
                    -- 门必须面向玩家
                    ------------------------------------------------

                    Coffin:
                        PivotTo(
                            FinalCF
                        )

                    local ToPlayer =
                        Root.Position
                        -
                        FinalCF.Position

                    FaceCoffinDoorToward(
                        Coffin,
                        ToPlayer
                    )

                    FinalCF =
                        Coffin:
                            GetPivot()

                    local Underground =
                        FinalCF
                        *
                        CFrame.new(
                            0,
                            -7,
                            0
                        )

                    Coffin:
                        PivotTo(
                            Underground
                        )

                    table.insert(
                        CTX.EdoTenseiState.Coffins,
                        Coffin
                    )

                    ------------------------------------------------
                    -- 少量地面烟
                    ------------------------------------------------

                    if SmokeTemplate then

                        SpawnSmoke(
                            SmokeTemplate,

                            CFrame.new(
                                FinalCF.Position
                                -
                                Vector3.new(
                                    0,
                                    2.3,
                                    0
                                )
                            )
                        )
                    end

                    TweenModel(
                        Coffin,
                        FinalCF,
                        1.05,
                        Enum.EasingStyle.Back,
                        Enum.EasingDirection.Out
                    )

                    task.wait(
                        0.12
                    )
                end

                CoffinTemplate:
                    Destroy()

                if SmokeTemplate then

                    SmokeTemplate:
                        Destroy()
                end

                ------------------------------------------------
                -- 棺材完全升起
                ------------------------------------------------

                task.wait(
                    1.05
                )

                ------------------------------------------------
                -- 施术者开始起身
                ------------------------------------------------

                if RestoreCasterPose then

                    task.spawn(
                        function()

                            pcall(
                                RestoreCasterPose
                            )

                            if
                                CTX.EdoTenseiState.RestoreCasterPose
                                ==
                                RestoreCasterPose
                            then

                                CTX.EdoTenseiState.RestoreCasterPose =
                                    nil
                            end
                        end
                    )
                end

                ------------------------------------------------
                -- FRIENDS INSIDE COFFIN
                ------------------------------------------------

                local SummonData =
                    {}

                for Index =
                    1,
                    Count
                do

                    local Friend =
                        Friends[
                            Index
                        ]

                    local Coffin =
                        CTX.EdoTenseiState.Coffins[
                            Index
                        ]

                    if
                        Friend
                        and
                        Coffin
                    then

                        local Avatar =
                            CreateFriendAvatar(
                                Friend
                            )

                        if Avatar then

                            Avatar.Parent =
                                Folder

                            local CoffinCF =
                                Coffin:
                                    GetPivot()

                            ------------------------------------------------
                            -- 棺材 -> 玩家方向
                            ------------------------------------------------

                            local Outward =
                                Root.Position
                                -
                                CoffinCF.Position

                            Outward =
                                Vector3.new(
                                    Outward.X,
                                    0,
                                    Outward.Z
                                )

                            if
                                Outward.Magnitude
                                <
                                0.01
                            then

                                Outward =
                                    -Root.CFrame.LookVector
                            end

                            Outward =
                                Outward.Unit

                            ------------------------------------------------
                            -- 人物先藏在棺材中心
                            ------------------------------------------------

                            local InsidePosition =
                                CoffinCF.Position
                                -
                                Outward
                                *
                                0.20
                                +
                                Vector3.new(
                                    0,
                                    -0.65,
                                    0
                                )

                            local InsideCF =
                                CFrame.lookAt(
                                    InsidePosition,
                                    InsidePosition
                                    +
                                    Outward
                                )

                            Avatar:
                                PivotTo(
                                    InsideCF
                                )

                            ------------------------------------------------
                            -- 最后站的位置
                            ------------------------------------------------

                            local FinalPosition =
                                InsidePosition
                                +
                                Outward
                                *
                                4.2

                            table.insert(
                                CTX.EdoTenseiState.Summons,
                                Avatar
                            )

                            SummonData[
                                Index
                            ] = {

                                Character =
                                    Avatar,

                                Coffin =
                                    Coffin,

                                Friend =
                                    Friend,

                                Outward =
                                    Outward,

                                FinalPosition =
                                    FinalPosition,
                            }
                        end
                    end
                end

                ------------------------------------------------
                -- 停顿
                ------------------------------------------------

                task.wait(
                    0.30
                )

                ------------------------------------------------
                -- DOORS EXPLODE
                ------------------------------------------------

                for Index =
                    1,
                    Count
                do

                    local Data =
                        SummonData[
                            Index
                        ]

                    if Data then

                        BlastCoffinDoor(
                            Data.Coffin,
                            Data.Outward
                        )
                    end
                end

                ------------------------------------------------
                -- 门先飞出去一点
                ------------------------------------------------

                task.wait(
                    0.28
                )

                ------------------------------------------------
                -- REAL WALK OUT
                ------------------------------------------------

                local function WalkOut(
                    Data
                )

                    local Avatar =
                        Data.Character

                    if
                        not Avatar
                        or
                        not Avatar.Parent
                    then
                        return
                    end

                    local Humanoid =
                        Avatar:
                            FindFirstChildOfClass(
                                "Humanoid"
                            )

                    local HRP =
                        Avatar:
                            FindFirstChild(
                                "HumanoidRootPart"
                            )

                    if
                        not Humanoid
                        or
                        not HRP
                    then
                        return
                    end

                    ------------------------------------------------
                    -- 身体允许动画
                    ------------------------------------------------

                    for _, Part in ipairs(
                        Avatar:
                            GetDescendants()
                    ) do

                        if
                            Part:IsA(
                                "BasePart"
                            )
                        then

                            Part.CanCollide =
                                false

                            Part.CanTouch =
                                false

                            Part.CanQuery =
                                false

                            if Part ~= HRP then

                                Part.Anchored =
                                    false
                            end
                        end
                    end

                    HRP.Anchored =
                        true

                    Humanoid.AutoRotate =
                        false

                    ------------------------------------------------
                    -- ANIMATOR
                    ------------------------------------------------

                    local Animator =
                        Humanoid:
                            FindFirstChildOfClass(
                                "Animator"
                            )

                    if not Animator then

                        Animator =
                            Instance.new(
                                "Animator"
                            )

                        Animator.Parent =
                            Humanoid
                    end

                    ------------------------------------------------
                    -- 停掉旧动作
                    ------------------------------------------------

                    for _, Track in ipairs(
                        Animator:
                            GetPlayingAnimationTracks()
                    ) do

                        pcall(
                            function()

                                Track:
                                    Stop(
                                        0.1
                                    )
                            end
                        )
                    end

                    ------------------------------------------------
                    -- R6/R15 WALK
                    ------------------------------------------------

                    local Animation =
                        Instance.new(
                            "Animation"
                        )

                    if
                        IsR6Character(
                            Avatar
                        )
                    then

                        Animation.AnimationId =
                            R6_WALK
                    else

                        Animation.AnimationId =
                            R15_WALK
                    end

                    local Track

                    local Loaded =
                        pcall(
                            function()

                                Track =
                                    Animator:
                                        LoadAnimation(
                                            Animation
                                        )
                            end
                        )

                    if
                        Loaded
                        and
                        Track
                    then

                        Track.Looped =
                            true

                        Track.Priority =
                            Enum.AnimationPriority.Movement

                        Track:
                            Play(
                                0.10
                            )
                    end

                    ------------------------------------------------
                    -- 找地面高度
                    ------------------------------------------------

                    local FinalPosition =
                        Data.FinalPosition

                    local Parameters =
                        RaycastParams.new()

                    Parameters.FilterType =
                        Enum.RaycastFilterType.Exclude

                    Parameters.FilterDescendantsInstances = {
                        Folder,
                        Avatar,
                    }

                    local Hit =
                        workspace:
                            Raycast(
                                FinalPosition
                                +
                                Vector3.new(
                                    0,
                                    8,
                                    0
                                ),

                                Vector3.new(
                                    0,
                                    -30,
                                    0
                                ),

                                Parameters
                            )

                    if Hit then

                        FinalPosition =
                            Vector3.new(
                                FinalPosition.X,

                                Hit.Position.Y
                                +
                                Humanoid.HipHeight
                                +
                                HRP.Size.Y
                                /
                                2,

                                FinalPosition.Z
                            )
                    end

                    local FinalCF =
                        CFrame.lookAt(
                            FinalPosition,
                            FinalPosition
                            +
                            Data.Outward
                        )

                    ------------------------------------------------
                    -- 人物走出去
                    --
                    -- Root 位置移动
                    -- Animator 同时让手腿真正走路
                    ------------------------------------------------

                    local MoveTween =
                        TweenModel(
                            Avatar,
                            FinalCF,
                            1.35,
                            Enum.EasingStyle.Linear,
                            Enum.EasingDirection.Out
                        )

                    if MoveTween then

                        MoveTween.Completed:
                            Wait()
                    else

                        task.wait(
                            1.35
                        )
                    end

                    ------------------------------------------------
                    -- STOP WALK
                    ------------------------------------------------

                    if Track then

                        pcall(
                            function()

                                Track:
                                    Stop(
                                        0.15
                                    )
                            end
                        )
                    end

                    Animation:
                        Destroy()

                    ------------------------------------------------
                    -- IDLE
                    ------------------------------------------------

                    PlayRandomIdle(
                        Avatar
                    )
                end

                ------------------------------------------------
                -- 四个好友稍微错开走
                ------------------------------------------------

                for Index =
                    1,
                    Count
                do

                    local Data =
                        SummonData[
                            Index
                        ]

                    if Data then

                        task.spawn(
                            function()

                                task.wait(
                                    (
                                        Index - 1
                                    )
                                    *
                                    0.08
                                )

                                WalkOut(
                                    Data
                                )
                            end
                        )
                    end
                end

                task.wait(
                    1.7
                )

                ------------------------------------------------
                -- DONE
                ------------------------------------------------

                if
                    MyGeneration
                    ==
                    CTX.EdoTenseiState.Generation
                then

                    CTX.Notify(
                        "秽土转生",
                        tostring(
                            Count
                        )
                        ..
                        " 名好友已完成秽土转生",
                        "sparkles",
                        4
                    )
                end
            end

        --------------------------------------------------------
        -- UI
        --------------------------------------------------------

        local EntertainmentLeft =
            CTX.Tabs.Entertainment:
                AddGroupbox({

                    Side =
                        "Left",

                    Name =
                        "秽土转生",

                    Description =
                        "EDO TENSEI",

                    IconName =
                        "sparkles",
                })

        local EntertainmentRight =
            CTX.Tabs.Entertainment:
                AddGroupbox({

                    Side =
                        "Right",

                    Name =
                        "召唤控制",

                    Description =
                        "SUMMON",

                    IconName =
                        "users",
                })

        --------------------------------------------------------
        -- SUMMON BUTTON
        --------------------------------------------------------

        EntertainmentLeft:
            AddButton({

                Text =
                    "发动秽土转生",

                Icon =
                    "sparkles",

                Func =
                    function()

                        task.spawn(
                            function()

                                local Success,
                                    ErrorMessage =
                                    xpcall(
                                        CTX.StartEdoTensei,
                                        debug.traceback
                                    )

                                if not Success then

                                    CTX.EdoTenseiState.Active =
                                        false

                                    warn(
                                        "[CART3R EDO TENSEI]\n"
                                        ..
                                        tostring(
                                            ErrorMessage
                                        )
                                    )

                                    CTX.Notify(
                                        "秽土转生",
                                        "发动失败，查看执行器控制台",
                                        "triangle-alert",
                                        5
                                    )
                                end
                            end
                        )
                    end,
            })

        --------------------------------------------------------
        -- CLEAR BUTTON
        --------------------------------------------------------

        EntertainmentLeft:
            AddButton({

                Text =
                    "解除秽土转生",

                Icon =
                    "trash-2",

                Func =
                    function()

                        CTX.ClearEdoTensei()

                        CTX.Notify(
                            "秽土转生",
                            "所有召唤物已清除",
                            "trash-2",
                            3
                        )
                    end,
            })

        --------------------------------------------------------
        -- INFORMATION
        --------------------------------------------------------

        EntertainmentRight:
            AddLabel(
                "客户端娱乐效果"
            )

        EntertainmentRight:
            AddLabel(
                "随机抽取最多 4 名 Roblox 好友"
            )

        EntertainmentRight:
            AddLabel(
                "棺材 / 烟雾均使用外部 3D / VFX 素材"
            )

        print(
            "[CART3R] Edo Tensei entertainment ready"
        )
    end
)

--============================================================
-- MISC UI
--============================================================

CART3R_Module(
    "MISC UI",

    function()

        local Tabs =
            CTX.Tabs

        local MiscLeft =
            Tabs.Misc:
                AddGroupbox({

                    Side =
                        "Left",

                    Name =
                        "服务器",

                    Description =
                        "SERVER",

                    IconName =
                        "server",
                })

        local MiscRight =
            Tabs.Misc:
                AddGroupbox({

                    Side =
                        "Right",

                    Name =
                        "工具",

                    Description =
                        "TOOLS",

                    IconName =
                        "wrench",
                })

        --------------------------------------------------------
        -- REJOIN SAME SERVER
        --------------------------------------------------------

        MiscLeft:AddButton({

            Text =
                "重新加入服务器",

            Icon =
                "rotate-cw",

            Func =
                function()

                    CTX.Notify(
                        "服务器",
                        "正在重新加入...",
                        "rotate-cw",
                        2
                    )

                    pcall(
                        function()

                            CTX.TeleportService:
                                TeleportToPlaceInstance(
                                    game.PlaceId,
                                    game.JobId,
                                    CTX.LocalPlayer
                                )
                        end
                    )
                end,
        })

        --------------------------------------------------------
        -- REENTER
        --------------------------------------------------------

        MiscLeft:AddButton({

            Text =
                "重新进入游戏",

            Icon =
                "log-in",

            Func =
                function()

                    pcall(
                        function()

                            CTX.TeleportService:
                                Teleport(
                                    game.PlaceId,
                                    CTX.LocalPlayer
                                )
                        end
                    )
                end,
        })

        --------------------------------------------------------
        -- RESET
        --------------------------------------------------------

        MiscLeft:AddButton({

            Text =
                "重置角色",

            Icon =
                "refresh-cw",

            Func =
                function()

                    local Humanoid =
                        CTX.GetHumanoid()

                    if Humanoid then

                        pcall(
                            function()

                                Humanoid.Health =
                                    0
                            end
                        )
                    end
                end,
        })

        --------------------------------------------------------
        -- COPY PLACE ID
        --------------------------------------------------------

        MiscRight:AddButton({

            Text =
                "复制 PlaceId",

            Icon =
                "copy",

            Func =
                function()

                    if
                        type(setclipboard)
                        ==
                        "function"
                    then

                        setclipboard(
                            tostring(
                                game.PlaceId
                            )
                        )

                        CTX.Notify(
                            "工具",
                            "PlaceId 已复制",
                            "copy",
                            2
                        )

                    else

                        CTX.Notify(
                            "工具",
                            tostring(
                                game.PlaceId
                            ),
                            "info",
                            3
                        )
                    end
                end,
        })

        --------------------------------------------------------
        -- COPY JOB ID
        --------------------------------------------------------

        MiscRight:AddButton({

            Text =
                "复制 JobId",

            Icon =
                "copy",

            Func =
                function()

                    if
                        type(setclipboard)
                        ==
                        "function"
                    then

                        setclipboard(
                            tostring(
                                game.JobId
                            )
                        )

                        CTX.Notify(
                            "工具",
                            "JobId 已复制",
                            "copy",
                            2
                        )

                    else

                        CTX.Notify(
                            "工具",
                            tostring(
                                game.JobId
                            ),
                            "info",
                            3
                        )
                    end
                end,
        })

        --------------------------------------------------------
        -- MUSIC DEBUG
        --------------------------------------------------------

        MiscRight:AddButton({

            Text =
                "打印音乐调试信息",

            Icon =
                "terminal",

            Func =
                function()

                    if CTX.PrintMusicDebug then

                        CTX.PrintMusicDebug()

                        CTX.Notify(
                            "音乐调试",
                            "信息已打印到控制台",
                            "terminal",
                            2
                        )
                    end
                end,
        })
    end
)

--============================================================
-- CONFIG SYSTEM
-- 整个脚本配置保存 / 自动保存 / 自动加载
--============================================================

CART3R_Module(
    "CONFIG SYSTEM",

    function()

        local Library =
            CTX.Library

        local HttpService =
            game:GetService(
                "HttpService"
            )

        --------------------------------------------------------
        -- PATH
        --------------------------------------------------------

        CTX.ConfigRootFolder =
            "CART3R"

        CTX.ConfigFolder =
            "CART3R/configs"

        CTX.ConfigMetaFile =
            "CART3R/config-meta.json"

        CTX.ConfigDefaultName =
            "default"

        CTX.ConfigLoading =
            false

        CTX.ConfigSaveGeneration =
            0

        CTX.ConfigBoundControls =
            {}

        CTX.ConfigMeta = {

            Name =
                "default",

            AutoSave =
                true,

            AutoLoad =
                true,
        }

        --------------------------------------------------------
        -- 不保存这些临时控件
        --------------------------------------------------------

        CTX.ConfigExcluded =
        {
            ----------------------------------------------------
            -- 配置系统自己的控件
            ----------------------------------------------------

            ConfigNameInput =
                true,

            ConfigAutoSave =
                true,

            ConfigAutoLoad =
                true,

            ----------------------------------------------------
            -- 玩家临时选择
            ----------------------------------------------------

            PlayerTarget =
                true,

            ----------------------------------------------------
            -- 动作搜索 / 动态列表
            ----------------------------------------------------

            EmoteSearch =
                true,

            EmoteSelected =
                true,

            EmoteFavoriteSelected =
                true,

            AnimationSearch =
                true,

            AnimationSelected =
                true,

            AnimationFavoriteSelected =
                true,

            ----------------------------------------------------
            -- 网易云音乐临时状态
            ----------------------------------------------------

            MusicSearchInput =
                true,

            MusicSearchResult =
                true,

            MusicFavoriteList =
                true,

            MusicSeek =
                true,

            ----------------------------------------------------
            -- Roblox 音乐临时输入/列表
            ----------------------------------------------------

            RobloxMusicIdInput =
                true,

            RobloxMusicFavoriteList =
                true,
        }

        --------------------------------------------------------
        -- CREATE FOLDER
        --------------------------------------------------------

        CTX.EnsureConfigFolder =
            function()

                if
                    type(makefolder)
                    ~=
                    "function"
                then

                    return false
                end

                if
                    type(isfolder)
                    ==
                    "function"
                then

                    if
                        not isfolder(
                            CTX.ConfigRootFolder
                        )
                    then

                        pcall(
                            makefolder,
                            CTX.ConfigRootFolder
                        )
                    end

                    if
                        not isfolder(
                            CTX.ConfigFolder
                        )
                    then

                        pcall(
                            makefolder,
                            CTX.ConfigFolder
                        )
                    end

                else

                    pcall(
                        makefolder,
                        CTX.ConfigRootFolder
                    )

                    pcall(
                        makefolder,
                        CTX.ConfigFolder
                    )
                end

                return true
            end

        --------------------------------------------------------
        -- CLEAN CONFIG NAME
        --------------------------------------------------------

        CTX.CleanConfigName =
            function(Name)

                Name =
                    tostring(
                        Name
                        or
                        ""
                    )

                Name =
                    Name:
                        gsub(
                            "^%s+",
                            ""
                        ):
                        gsub(
                            "%s+$",
                            ""
                        )

                Name =
                    Name:
                        gsub(
                            "[^%w%-%_ ]",
                            ""
                        )

                Name =
                    Name:
                        gsub(
                            "%s+",
                            "_"
                        )

                if
                    Name
                    ==
                    ""
                then

                    Name =
                        CTX.ConfigDefaultName
                end

                return Name
            end

        --------------------------------------------------------
        -- CONFIG PATH
        --------------------------------------------------------

        CTX.GetConfigPath =
            function(Name)

                Name =
                    CTX.CleanConfigName(
                        Name
                    )

                return
                    CTX.ConfigFolder
                    ..
                    "/"
                    ..
                    Name
                    ..
                    ".json"
            end

        --------------------------------------------------------
        -- VALUE -> JSON SAFE
        --------------------------------------------------------

        CTX.ConfigSerializeValue =
            function(Value)

                local LuaType =
                    type(Value)

                ------------------------------------------------
                -- BASIC
                ------------------------------------------------

                if
                    LuaType
                    ==
                    "boolean"
                    or
                    LuaType
                    ==
                    "string"
                then

                    return Value
                end

                if
                    LuaType
                    ==
                    "number"
                then

                    if
                        Value
                        ~= Value
                    then

                        return nil
                    end

                    if
                        Value
                        ==
                        math.huge
                        or
                        Value
                        ==
                        -math.huge
                    then

                        return nil
                    end

                    return Value
                end

                ------------------------------------------------
                -- ROBLOX TYPES
                ------------------------------------------------

                local RobloxType =
                    typeof(Value)

                if
                    RobloxType
                    ==
                    "Color3"
                then

                    return {

                        __CART3R_TYPE =
                            "Color3",

                        R =
                            Value.R,

                        G =
                            Value.G,

                        B =
                            Value.B,
                    }
                end

                ------------------------------------------------
                -- TABLE
                ------------------------------------------------

                if
                    LuaType
                    ==
                    "table"
                then

                    local Result =
                        {}

                    local IsArray =
                        true

                    local Count =
                        0

                    local Highest =
                        0

                    for Key, _
                    in pairs(Value)
                    do

                        Count +=
                            1

                        if
                            type(Key)
                            ~=
                            "number"
                            or
                            Key
                            <
                            1
                            or
                            Key
                            % 1
                            ~=
                            0
                        then

                            IsArray =
                                false

                        else

                            if
                                Key
                                >
                                Highest
                            then

                                Highest =
                                    Key
                            end
                        end
                    end

                    if
                        IsArray
                        and
                        Highest
                        ==
                        Count
                    then

                        for Index =
                            1,
                            Highest
                        do

                            Result[Index] =
                                CTX.ConfigSerializeValue(
                                    Value[Index]
                                )
                        end

                    else

                        for Key, Item
                        in pairs(Value)
                        do

                            local Encoded =
                                CTX.ConfigSerializeValue(
                                    Item
                                )

                            if
                                Encoded
                                ~=
                                nil
                            then

                                Result[
                                    tostring(Key)
                                ] =
                                    Encoded
                            end
                        end
                    end

                    return Result
                end

                ------------------------------------------------
                -- UNSUPPORTED
                ------------------------------------------------

                return nil
            end

        --------------------------------------------------------
        -- JSON SAFE -> VALUE
        --------------------------------------------------------

        CTX.ConfigDeserializeValue =
            function(Value)

                if
                    type(Value)
                    ~=
                    "table"
                then

                    return Value
                end

                if
                    Value.__CART3R_TYPE
                    ==
                    "Color3"
                then

                    return Color3.new(

                        tonumber(
                            Value.R
                        )
                        or
                        0,

                        tonumber(
                            Value.G
                        )
                        or
                        0,

                        tonumber(
                            Value.B
                        )
                        or
                        0
                    )
                end

                local Result =
                    {}

                for Key, Item
                in pairs(Value)
                do

                    Result[Key] =
                        CTX.ConfigDeserializeValue(
                            Item
                        )
                end

                return Result
            end

        --------------------------------------------------------
        -- GET CURRENT CONFIG NAME
        --------------------------------------------------------

        CTX.GetCurrentConfigName =
            function()

                local Option =
                    Library.Options
                    and
                    Library.Options.ConfigNameInput

                local Name =
                    Option
                    and
                    Option.Value
                    or
                    CTX.ConfigMeta.Name
                    or
                    CTX.ConfigDefaultName

                return
                    CTX.CleanConfigName(
                        Name
                    )
            end

        --------------------------------------------------------
        -- SAVE META
        --------------------------------------------------------

        CTX.SaveConfigMeta =
            function()

                if
                    type(writefile)
                    ~=
                    "function"
                then

                    return false
                end

                CTX.EnsureConfigFolder()

                local AutoSave =
                    CTX.ConfigMeta.AutoSave

                local AutoLoad =
                    CTX.ConfigMeta.AutoLoad

                if
                    Library.Toggles
                    and
                    Library.Toggles.ConfigAutoSave
                then

                    AutoSave =
                        Library.Toggles.ConfigAutoSave.Value
                        ==
                        true
                end

                if
                    Library.Toggles
                    and
                    Library.Toggles.ConfigAutoLoad
                then

                    AutoLoad =
                        Library.Toggles.ConfigAutoLoad.Value
                        ==
                        true
                end

                CTX.ConfigMeta = {

                    Name =
                        CTX.GetCurrentConfigName(),

                    AutoSave =
                        AutoSave
                        ==
                        true,

                    AutoLoad =
                        AutoLoad
                        ==
                        true,
                }

                local Success,
                    Encoded =
                    pcall(
                        function()

                            return
                                HttpService:
                                    JSONEncode(
                                        CTX.ConfigMeta
                                    )
                        end
                    )

                if
                    not Success
                then

                    return false
                end

                return pcall(
                    writefile,
                    CTX.ConfigMetaFile,
                    Encoded
                )
            end

        --------------------------------------------------------
        -- LOAD META
        --------------------------------------------------------

        CTX.LoadConfigMeta =
            function()

                if
                    type(isfile)
                    ~=
                    "function"
                    or
                    type(readfile)
                    ~=
                    "function"
                then

                    return
                end

                if
                    not isfile(
                        CTX.ConfigMetaFile
                    )
                then

                    return
                end

                local Success,
                    Data =
                    pcall(
                        function()

                            return
                                HttpService:
                                    JSONDecode(
                                        readfile(
                                            CTX.ConfigMetaFile
                                        )
                                    )
                        end
                    )

                if
                    not Success
                    or
                    type(Data)
                    ~=
                    "table"
                then

                    return
                end

                CTX.ConfigMeta.Name =
                    CTX.CleanConfigName(
                        Data.Name
                        or
                        "default"
                    )

                CTX.ConfigMeta.AutoSave =
                    Data.AutoSave
                    ~=
                    false

                CTX.ConfigMeta.AutoLoad =
                    Data.AutoLoad
                    ~=
                    false

                ------------------------------------------------
                -- 更新 UI
                ------------------------------------------------

                pcall(
                    function()

                        if
                            Library.Options.ConfigNameInput
                        then

                            Library.Options.ConfigNameInput:
                                SetValue(
                                    CTX.ConfigMeta.Name
                                )
                        end
                    end
                )

                pcall(
                    function()

                        if
                            Library.Toggles.ConfigAutoSave
                        then

                            Library.Toggles.ConfigAutoSave:
                                SetValue(
                                    CTX.ConfigMeta.AutoSave
                                )
                        end
                    end
                )

                pcall(
                    function()

                        if
                            Library.Toggles.ConfigAutoLoad
                        then

                            Library.Toggles.ConfigAutoLoad:
                                SetValue(
                                    CTX.ConfigMeta.AutoLoad
                                )
                        end
                    end
                )
            end

        --------------------------------------------------------
        -- SAVE CONFIG
        --------------------------------------------------------

        CTX.SaveConfig =
            function(
                Name,
                Silent
            )

                if
                    type(writefile)
                    ~=
                    "function"
                then

                    if
                        not Silent
                    then

                        CTX.Notify(
                            "配置",
                            "当前执行器不支持 writefile",
                            "triangle-alert",
                            3
                        )
                    end

                    return false
                end

                Name =
                    CTX.CleanConfigName(
                        Name
                        or
                        CTX.GetCurrentConfigName()
                    )

                CTX.EnsureConfigFolder()

                local Config =
                {
                    Version =
                        1,

                    Name =
                        Name,

                    Toggles =
                        {},

                    Options =
                        {},
                }

                ------------------------------------------------
                -- TOGGLES
                ------------------------------------------------

                for Key, Control
                in pairs(
                    Library.Toggles
                    or
                    {}
                )
                do

                    if
                        not CTX.ConfigExcluded[Key]
                        and
                        Control
                    then

                        local Encoded =
                            CTX.ConfigSerializeValue(
                                Control.Value
                            )

                        if
                            Encoded
                            ~=
                            nil
                        then

                            Config.Toggles[
                                Key
                            ] =
                                Encoded
                        end
                    end
                end

                ------------------------------------------------
                -- OPTIONS
                ------------------------------------------------

                for Key, Control
                in pairs(
                    Library.Options
                    or
                    {}
                )
                do

                    if
                        not CTX.ConfigExcluded[Key]
                        and
                        Control
                    then

                        local Encoded =
                            CTX.ConfigSerializeValue(
                                Control.Value
                            )

                        if
                            Encoded
                            ~=
                            nil
                        then

                            Config.Options[
                                Key
                            ] =
                                Encoded
                        end
                    end
                end

                ------------------------------------------------
                -- JSON
                ------------------------------------------------

                local Success,
                    Encoded =
                    pcall(
                        function()

                            return
                                HttpService:
                                    JSONEncode(
                                        Config
                                    )
                        end
                    )

                if
                    not Success
                then

                    if
                        not Silent
                    then

                        CTX.Notify(
                            "配置",
                            "配置转换 JSON 失败",
                            "triangle-alert",
                            3
                        )
                    end

                    return false
                end

                local FileSuccess =
                    pcall(
                        writefile,
                        CTX.GetConfigPath(
                            Name
                        ),
                        Encoded
                    )

                if FileSuccess then

                    CTX.ConfigMeta.Name =
                        Name

                    CTX.SaveConfigMeta()

                    if
                        not Silent
                    then

                        CTX.Notify(
                            "配置",
                            "已保存配置："
                            ..
                            Name,
                            "save",
                            2
                        )
                    end
                end

                return
                    FileSuccess
            end

        --------------------------------------------------------
        -- APPLY CONTROL
        --------------------------------------------------------

        CTX.ApplyConfigControl =
            function(
                Control,
                Value
            )

                if not Control then
                    return
                end

                Value =
                    CTX.ConfigDeserializeValue(
                        Value
                    )

                if
                    Control.SetValue
                then

                    pcall(
                        function()

                            Control:
                                SetValue(
                                    Value
                                )
                        end
                    )

                else

                    pcall(
                        function()

                            Control.Value =
                                Value
                        end
                    )
                end
            end

        --------------------------------------------------------
        -- LOAD CONFIG
        --------------------------------------------------------

        CTX.LoadConfig =
            function(
                Name,
                Silent
            )

                if
                    type(isfile)
                    ~=
                    "function"
                    or
                    type(readfile)
                    ~=
                    "function"
                then

                    if
                        not Silent
                    then

                        CTX.Notify(
                            "配置",
                            "当前执行器不支持读取配置",
                            "triangle-alert",
                            3
                        )
                    end

                    return false
                end

                Name =
                    CTX.CleanConfigName(
                        Name
                        or
                        CTX.GetCurrentConfigName()
                    )

                local Path =
                    CTX.GetConfigPath(
                        Name
                    )

                if
                    not isfile(
                        Path
                    )
                then

                    if
                        not Silent
                    then

                        CTX.Notify(
                            "配置",
                            "配置不存在："
                            ..
                            Name,
                            "info",
                            3
                        )
                    end

                    return false
                end

                local Success,
                    Config =
                    pcall(
                        function()

                            return
                                HttpService:
                                    JSONDecode(
                                        readfile(
                                            Path
                                        )
                                    )
                        end
                    )

                if
                    not Success
                    or
                    type(Config)
                    ~=
                    "table"
                then

                    if
                        not Silent
                    then

                        CTX.Notify(
                            "配置",
                            "配置文件损坏或无法读取",
                            "triangle-alert",
                            3
                        )
                    end

                    return false
                end

                CTX.ConfigLoading =
                    true

                ------------------------------------------------
                -- TOGGLES
                ------------------------------------------------

                if
                    type(
                        Config.Toggles
                    )
                    ==
                    "table"
                then

                    for Key, Value
                    in pairs(
                        Config.Toggles
                    )
                    do

                        if
                            not CTX.ConfigExcluded[Key]
                        then

                            CTX.ApplyConfigControl(

                                Library.Toggles
                                and
                                Library.Toggles[Key],

                                Value
                            )
                        end
                    end
                end

                ------------------------------------------------
                -- OPTIONS
                ------------------------------------------------

                if
                    type(
                        Config.Options
                    )
                    ==
                    "table"
                then

                    for Key, Value
                    in pairs(
                        Config.Options
                    )
                    do

                        if
                            not CTX.ConfigExcluded[Key]
                        then

                            CTX.ApplyConfigControl(

                                Library.Options
                                and
                                Library.Options[Key],

                                Value
                            )
                        end
                    end
                end

                task.wait()

CTX.ConfigLoading =
    false

--------------------------------------------------------
-- 配置加载完成后刷新需要重新构建的功能
--------------------------------------------------------

pcall(
    function()

        ------------------------------------------------
        -- 天气
        ------------------------------------------------

        if
            CTX.ApplyWeather
            and
            Library.Options.WeatherMode
        then

            CTX.ApplyWeather()
        end

        ------------------------------------------------
        -- 环境
        ------------------------------------------------

        if CTX.ApplyWorldSettings then

            CTX.ApplyWorldSettings()
        end

    end
)

CTX.ConfigMeta.Name =
    Name

                pcall(
                    function()

                        if
                            Library.Options.ConfigNameInput
                        then

                            Library.Options.ConfigNameInput:
                                SetValue(
                                    Name
                                )
                        end
                    end
                )

                CTX.SaveConfigMeta()

                if
                    not Silent
                then

                    CTX.Notify(
                        "配置",
                        "已加载配置："
                        ..
                        Name,
                        "folder-open",
                        2
                    )
                end

                return true
            end

        --------------------------------------------------------
        -- DELETE CONFIG
        --------------------------------------------------------

        CTX.DeleteConfig =
            function(Name)

                if
                    type(isfile)
                    ~=
                    "function"
                    or
                    type(delfile)
                    ~=
                    "function"
                then

                    CTX.Notify(
                        "配置",
                        "当前执行器不支持删除文件",
                        "triangle-alert",
                        3
                    )

                    return false
                end

                Name =
                    CTX.CleanConfigName(
                        Name
                        or
                        CTX.GetCurrentConfigName()
                    )

                local Path =
                    CTX.GetConfigPath(
                        Name
                    )

                if
                    not isfile(
                        Path
                    )
                then

                    CTX.Notify(
                        "配置",
                        "这个配置不存在",
                        "info",
                        2
                    )

                    return false
                end

                local Success =
                    pcall(
                        delfile,
                        Path
                    )

                if Success then

                    CTX.Notify(
                        "配置",
                        "已删除配置："
                        ..
                        Name,
                        "trash",
                        2
                    )
                end

                return Success
            end

        --------------------------------------------------------
        -- AUTO SAVE
        --------------------------------------------------------

        CTX.ScheduleConfigSave =
            function()

                if
                    CTX.ConfigLoading
                then

                    return
                end

                local Toggle =
                    Library.Toggles
                    and
                    Library.Toggles.ConfigAutoSave

                local Enabled =
                    Toggle
                    and
                    Toggle.Value
                    ==
                    true

                if not Enabled then
                    return
                end

                CTX.ConfigSaveGeneration +=
                    1

                local Generation =
                    CTX.ConfigSaveGeneration

                ------------------------------------------------
                -- 防抖
                -- 连续操作滑块时只会最后保存一次
                ------------------------------------------------

                task.delay(
                    0.8,

                    function()

                        if
                            Generation
                            ~=
                            CTX.ConfigSaveGeneration
                        then

                            return
                        end

                        if
                            CTX.ConfigLoading
                        then

                            return
                        end

                        local CurrentToggle =
                            Library.Toggles
                            and
                            Library.Toggles.ConfigAutoSave

                        if
                            not CurrentToggle
                            or
                            CurrentToggle.Value
                            ~=
                            true
                        then

                            return
                        end

                        CTX.SaveConfig(
                            nil,
                            true
                        )
                    end
                )
            end

        --------------------------------------------------------
        -- BIND AUTO SAVE
        --------------------------------------------------------

        CTX.BindConfigAutoSave =
            function()

                ------------------------------------------------
                -- TOGGLES
                ------------------------------------------------

                for Key, Control
                in pairs(
                    Library.Toggles
                    or
                    {}
                )
                do

                    if
                        not CTX.ConfigExcluded[Key]
                        and
                        Control
                        and
                        Control.OnChanged
                        and
                        not CTX.ConfigBoundControls[
                            Control
                        ]
                    then

                        CTX.ConfigBoundControls[
                            Control
                        ] =
                            true

                        pcall(
                            function()

                                Control:
                                    OnChanged(
                                        function()

                                            CTX.ScheduleConfigSave()

                                        end
                                    )
                            end
                        )
                    end
                end

                ------------------------------------------------
                -- OPTIONS
                ------------------------------------------------

                for Key, Control
                in pairs(
                    Library.Options
                    or
                    {}
                )
                do

                    if
                        not CTX.ConfigExcluded[Key]
                        and
                        Control
                        and
                        Control.OnChanged
                        and
                        not CTX.ConfigBoundControls[
                            Control
                        ]
                    then

                        CTX.ConfigBoundControls[
                            Control
                        ] =
                            true

                        pcall(
                            function()

                                Control:
                                    OnChanged(
                                        function()

                                            CTX.ScheduleConfigSave()

                                        end
                                    )
                            end
                        )
                    end
                end
            end

    end
)

--============================================================
-- SETTINGS UI
--============================================================

CART3R_Module(
    "SETTINGS UI",

    function()

        local Tabs =
            CTX.Tabs

        local Library =
            CTX.Library

        local SettingsLeft =
            Tabs.Settings:
                AddGroupbox({

                    Side =
                        "Left",

                    Name =
                        "界面设置",

                    Description =
                        "INTERFACE",

                    IconName =
                        "settings",
                })

        local SettingsRight =
            Tabs.Settings:
                AddGroupbox({

                    Side =
                        "Right",

                    Name =
                        "音乐维护",

                    Description =
    "MUSIC V11",

                    IconName =
                        "music",
                })

        --------------------------------------------------------
        -- CURSOR
        --------------------------------------------------------

        SettingsLeft:AddToggle(
            "SettingsShowCursor",
            {

                Text =
                    "自定义鼠标",

                Default =
                    false,
            }
        )

        if
            Library.Toggles.SettingsShowCursor
        then

            Library.Toggles.SettingsShowCursor:
                OnChanged(
                    function()

                        Library.ShowCustomCursor =
                            Library.Toggles.SettingsShowCursor.Value
                    end
                )
        end

        --------------------------------------------------------
        -- DPI
        --------------------------------------------------------

        SettingsLeft:AddSlider(
            "SettingsDPI",
            {

                Text =
                    "界面缩放",

                Default =
                    100,

                Min =
                    70,

                Max =
                    150,

                Rounding =
                    0,

                Suffix =
                    "%",
            }
        )

        if
            Library.Options.SettingsDPI
        then

            Library.Options.SettingsDPI:
                OnChanged(
                    function()

                        local Value =
                            tonumber(
                                Library.Options.SettingsDPI.Value
                            )
                            or
                            100

                        pcall(
                            function()

                                if Library.SetDPIScale then

                                    Library:
                                        SetDPIScale(
                                            Value
                                        )
                                end
                            end
                        )
                    end
                )
        end

--------------------------------------------------------
        -- CONFIG MANAGER
        --------------------------------------------------------

        SettingsLeft:
            AddDivider(
                "配置管理"
            )

        --------------------------------------------------------
        -- CONFIG NAME
        --------------------------------------------------------

        SettingsLeft:
            AddInput(
                "ConfigNameInput",

                {
                    Text =
                        "配置名称",

                    Placeholder =
                        "例如：default",

                    Default =
                        "default",

                    Numeric =
                        false,

                    Finished =
                        true,
                }
            )

        --------------------------------------------------------
        -- SAVE
        --------------------------------------------------------

        SettingsLeft:
            AddButton({

                Text =
                    "保存当前配置",

                Icon =
                    "save",

                Func =
                    function()

                        if CTX.SaveConfig then

                            CTX.SaveConfig()

                        end
                    end,
            })

        --------------------------------------------------------
        -- LOAD
        --------------------------------------------------------

        SettingsLeft:
            AddButton({

                Text =
                    "加载当前配置",

                Icon =
                    "folder-open",

                Func =
                    function()

                        if CTX.LoadConfig then

                            CTX.LoadConfig()

                        end
                    end,
            })

        --------------------------------------------------------
        -- DELETE
        --------------------------------------------------------

        SettingsLeft:
            AddButton({

                Text =
                    "删除当前配置",

                Icon =
                    "trash",

                Func =
                    function()

                        if CTX.DeleteConfig then

                            CTX.DeleteConfig()

                        end
                    end,
            })

        --------------------------------------------------------
        -- AUTO SAVE
        --------------------------------------------------------

        SettingsLeft:
            AddToggle(
                "ConfigAutoSave",

                {
                    Text =
                        "自动保存配置",

                    Default =
                        true,

                    Callback =
                        function(Value)

                            if
                                CTX.ConfigMeta
                            then

                                CTX.ConfigMeta.AutoSave =
                                    Value
                                    ==
                                    true
                            end

                            if
                                CTX.SaveConfigMeta
                            then

                                CTX.SaveConfigMeta()

                            end

                            ------------------------------------------------
                            -- 打开自动保存时立即保存一次
                            ------------------------------------------------

                            if
                                Value
                                ==
                                true
                                and
                                CTX.SaveConfig
                                and
                                not CTX.ConfigLoading
                            then

                                task.defer(
                                    function()

                                        CTX.SaveConfig(
                                            nil,
                                            true
                                        )

                                    end
                                )
                            end

                        end,
                }
            )

        --------------------------------------------------------
        -- AUTO LOAD
        --------------------------------------------------------

        SettingsLeft:
            AddToggle(
                "ConfigAutoLoad",

                {
                    Text =
                        "启动自动加载",

                    Default =
                        true,

                    Callback =
                        function(Value)

                            if
                                CTX.ConfigMeta
                            then

                                CTX.ConfigMeta.AutoLoad =
                                    Value
                                    ==
                                    true
                            end

                            if
                                CTX.SaveConfigMeta
                            then

                                CTX.SaveConfigMeta()

                            end

                        end,
                }
            )

        --------------------------------------------------------
        -- CONFIG NAME CHANGE
        --------------------------------------------------------

        task.defer(
            function()

                if
                    Library.Options.ConfigNameInput
                then

                    Library.Options.ConfigNameInput:
                        OnChanged(
                            function()

                                if
                                    CTX.ConfigLoading
                                then

                                    return
                                end

                                if
                                    CTX.ConfigMeta
                                then

                                    CTX.ConfigMeta.Name =
                                        CTX.GetCurrentConfigName()
                                end

                                if
                                    CTX.SaveConfigMeta
                                then

                                    CTX.SaveConfigMeta()
                                end

                            end
                        )
                end

            end
        )

        --------------------------------------------------------
        -- SIDEBAR
        --------------------------------------------------------

        SettingsLeft:AddButton({

            Text =
                "重新锁定侧栏",

            Icon =
                "panel-left-close",

            Func =
                function()

                    pcall(
                        function()

                            CTX.Window:
                                SetCompact(
                                    true
                                )

                            CTX.Window:
                                SetSidebarWidth(
                                    54
                                )
                        end
                    )
                end,
        })

        --------------------------------------------------------
        -- MUSIC
        --------------------------------------------------------

        SettingsRight:AddButton({

            Text =
                "重置音源状态",

            Icon =
                "refresh-cw",

            Func =
                function()

                    if CTX.ClearBadMusicCache then

                        CTX.ClearBadMusicCache()
                    end
                end,
        })

        SettingsRight:AddButton({

            Text =
                "删除本地音乐缓存",

            Icon =
                "trash",

            Func =
                function()

                    if CTX.ClearAudioCacheFiles then

                        CTX.ClearAudioCacheFiles()
                    end
                end,
        })

        SettingsRight:AddButton({

            Text =
                "停止当前音乐",

            Icon =
                "square",

            Func =
                function()

                    if CTX.StopMusic then

                        CTX.StopMusic()
                    end
                end,
        })

        SettingsRight:AddButton({

            Text =
                "打印音乐状态",

            Icon =
                "terminal",

            Func =
                function()

                    if CTX.PrintMusicDebug then

                        CTX.PrintMusicDebug()
                    end
                end,
        })

        --------------------------------------------------------
        -- EXECUTOR AUDIO SUPPORT TEST
        --------------------------------------------------------

        SettingsRight:AddButton({

            Text =
                "检查本地音频支持",

            Icon =
                "scan-search",

            Func =
                function()

                    local GetAsset =
                        CTX.GetCustomAssetFunction
                        and
                        CTX.GetCustomAssetFunction()

                    local Request =
                        CTX.GetExecutorRequest
                        and
                        CTX.GetExecutorRequest()

                    local FileSupport =
                        type(writefile)
                        ==
                        "function"
                        and
                        type(readfile)
                        ==
                        "function"
                        and
                        type(isfile)
                        ==
                        "function"

                    local Text =
                        "HTTP请求："
                        ..
                        (
                            Request
                            and
                            "支持"
                            or
                            "不支持"
                        )
                        ..
                        "\n文件系统："
                        ..
                        (
                            FileSupport
                            and
                            "支持"
                            or
                            "不支持"
                        )
                        ..
                        "\n本地Asset："
                        ..
                        (
                            GetAsset
                            and
                            "支持"
                            or
                            "不支持"
                        )

                    CTX.Notify(
                        "音乐兼容性",
                        Text,
                        GetAsset
                        and
                        "check"
                        or
                        "triangle-alert",
                        4
                    )
                end,
        })

        SettingsRight:AddDivider(
            "关闭脚本"
        )

        SettingsRight:AddButton({

            Text =
                "卸载 CART3R",

            Icon =
                "power",

            Func =
                function()

                    if CTX.Unload then

                        CTX.Unload()
                    end
                end,
        })

    end
)

--============================================================
-- OPTION BINDINGS
--============================================================

CART3R_Module(
    "OPTION BINDINGS",

    function()

        local Library =
            CTX.Library

        --------------------------------------------------------
        -- MOVEMENT
        --------------------------------------------------------

        local MovementOptions = {

            "WalkSpeedValue",

            "JumpPowerValue",
        }

        for _,
            Name
        in ipairs(
            MovementOptions
        ) do

            local Option =
                Library.Options[
                    Name
                ]

            if
                Option
                and
                Option.OnChanged
            then

                Option:
                    OnChanged(
                        function()

                            if CTX.ApplyMovementValues then

                                pcall(
                                    CTX.ApplyMovementValues
                                )
                            end
                        end
                    )
            end
        end

        --------------------------------------------------------
        -- PLAYER TARGET
        --------------------------------------------------------

        if
            Library.Options.PlayerTarget
            and
            Library.Options.PlayerTarget.OnChanged
        then

            Library.Options.PlayerTarget:
                OnChanged(
                    function()

                        if CTX.UpdatePlayerHighlights then

                            pcall(
                                CTX.UpdatePlayerHighlights
                            )
                        end

                        if CTX.UpdatePlayerInfo then

                            pcall(
                                CTX.UpdatePlayerInfo
                            )
                        end
                    end
                )
        end

        --------------------------------------------------------
        -- AIM HITBOX PREVIEW
        --------------------------------------------------------

        if
            Library.Options.AimHitbox
            and
            CTX.UpdateDummyAimSelection
        then

            CTX.UpdateDummyAimSelection()
        end
    end
)

--============================================================
-- CLEANUP
--============================================================

CART3R_Module(
    "CLEANUP",

    function()

        CTX.Disconnect =
            function(
                Connection
            )

                if Connection then

                    pcall(
                        function()

                            Connection:
                                Disconnect()
                        end
                    )
                end
            end

        --------------------------------------------------------
        -- UNLOAD
        --------------------------------------------------------

        CTX.Unload =
            function()

                if CTX.Unloaded then
                    return
                end

                CTX.Unloaded =
                    true

                ------------------------------------------------
                -- CANCEL MUSIC TASKS
                ------------------------------------------------

                CTX.MusicPlayGeneration =
                    (
                        CTX.MusicPlayGeneration
                        or
                        0
                    )
                    +
                    1

                CTX.LyricsGeneration =
                    (
                        CTX.LyricsGeneration
                        or
                        0
                    )
                    +
                    1


------------------------------------------------
-- EMOTE
------------------------------------------------

pcall(
    function()

        if CTX.StopCurrentEmote then

            CTX.StopCurrentEmote()
        end
    end
)

pcall(
    function()

        if CTX.RestoreOriginalAnimationPack then

            CTX.RestoreOriginalAnimationPack()
        end
    end
)


                ------------------------------------------------
                -- MUSIC
                ------------------------------------------------

                pcall(
                    function()

                        if CTX.MusicSound then

                            CTX.MusicSound:
                                Stop()
                        end
                    end
                )

                pcall(
    function()

        if CTX.Clear3DLyrics then

            CTX.Clear3DLyrics()
        end
    end
)

                ------------------------------------------------
                -- PLAYER
                ------------------------------------------------

                pcall(
                    CTX.RestoreNoClip
                )

                pcall(
                    CTX.RestoreMovement
                )

                ------------------------------------------------
                -- WORLD
                ------------------------------------------------

                pcall(
                    CTX.RestoreWorld
                )

                ------------------------------------------------
                -- PLAYER HIGHLIGHT
                ------------------------------------------------

                for Player
                in pairs(
                    CTX.PlayerHighlights
                    or
                    {}
                ) do

                    pcall(
                        function()

                            CTX.RemovePlayerHighlight(
                                Player
                            )
                        end
                    )
                end

                ------------------------------------------------
                -- PLAYER INFO
                ------------------------------------------------

                for Player
                in pairs(
                    CTX.PlayerInfoBillboards
                    or
                    {}
                ) do

                    pcall(
                        function()

                            CTX.RemovePlayerInfo(
                                Player
                            )
                        end
                    )
                end

                ------------------------------------------------
                -- ESP
                ------------------------------------------------

                for Player
                in pairs(
                    CTX.ESPObjects
                    or
                    {}
                ) do

                    pcall(
                        function()

                            CTX.RemoveESP(
                                Player
                            )
                        end
                    )
                end

                ------------------------------------------------
                -- CONNECTIONS
                ------------------------------------------------

                local Connections = {

    CTX.InfiniteJumpConnection,

    CTX.PlayerRuntimeConnection,

    CTX.CharacterAddedConnection,

    CTX.PlayerAddedConnection,

    CTX.PlayerRemovingConnection,

    CTX.ESPConnection,

    CTX.AimInputBegan,

    CTX.AimInputEnded,

    CTX.AimConnection,

    CTX.MusicEndedConnection,

    CTX.EmoteCharacterAddedConnection,

    -- 首页角色模型拖动
    CTX.HomeAvatarInputChangedConnection,

    -- 玩家角色模型拖动
    CTX.PlayerAvatarInputChangedConnection,
}

                for _,
                    Connection
                in ipairs(
                    Connections
                ) do

                    CTX.Disconnect(
                        Connection
                    )
                end

                ------------------------------------------------
                -- AIM UI
                ------------------------------------------------

                pcall(
                    function()

                        if CTX.AimFOVCircle then

                            CTX.AimFOVCircle.Visible =
                                false
                        end

                        if CTX.AimTargetDot then

                            CTX.AimTargetDot.Visible =
                                false
                        end

                        if CTX.AimLine then

                            CTX.AimLine.Visible =
                                false
                        end

                        if CTX.AimOverlay then

                            CTX.AimOverlay:
                                Destroy()
                        end
                    end
                )

                ------------------------------------------------
                -- WORLD LYRICS
                ------------------------------------------------

                pcall(
                    function()

                        if
                            CTX.WorldLyricFolder
                            and
                            CTX.WorldLyricFolder.Parent
                        then

                            CTX.WorldLyricFolder:
                                Destroy()
                        end
                    end
                )

                ------------------------------------------------
                -- MUSIC SOUND V11
                ------------------------------------------------

                pcall(
                    function()

                        if
                            CTX.MusicSound
                            and
                            CTX.MusicSound.Parent
                        then

                            CTX.MusicSound:
                                Stop()

                            CTX.MusicSound:
                                Destroy()
                        end
                    end
                )

                ------------------------------------------------
                -- LIBRARY
                ------------------------------------------------

                pcall(
                    function()

                        if
                            CTX.Library
                            and
                            CTX.Library.Unload
                            and
                            not CTX.Library.Unloaded
                        then

                            CTX.Library:
                                Unload()
                        end
                    end
                )

                print(
                    "[CART3R] V8 Unloaded"
                )
            end

        --------------------------------------------------------
        -- LIBRARY CALLBACK
        --------------------------------------------------------

        pcall(
            function()

                if
                    CTX.Library
                    and
                    type(
                        CTX.Library.OnUnload
                    )
                    ==
                    "function"
                then

                    CTX.Library:
                        OnUnload(
                            function()

                                if
                                    not CTX.Unloaded
                                then

                                    CTX.Unload()
                                end
                            end
                        )
                end
            end
        )
    end
)

--============================================================
-- FINAL BOOT
--============================================================

CART3R_Module(
    "FINAL BOOT",

    function()

        --------------------------------------------------------
        -- FORCE AIM OVERLAY OFF ON BOOT
        --------------------------------------------------------

        pcall(
            function()

                if CTX.AimFOVCircle then

                    CTX.AimFOVCircle.Visible =
                        false
                end

                if CTX.AimTargetDot then

                    CTX.AimTargetDot.Visible =
                        false
                end

                if CTX.AimLine then

                    CTX.AimLine.Visible =
                        false
                end
            end
        )

--------------------------------------------------------
        -- CONFIG AUTO LOAD
        --------------------------------------------------------

        pcall(
            function()

                ------------------------------------------------
                -- 先读取自动保存/自动加载状态
                ------------------------------------------------

                if
                    CTX.LoadConfigMeta
                then

                    CTX.LoadConfigMeta()
                end

                ------------------------------------------------
                -- 自动加载上次配置
                ------------------------------------------------

                local AutoLoad =
                    CTX.ConfigMeta
                    and
                    CTX.ConfigMeta.AutoLoad
                    ==
                    true

                if
                    AutoLoad
                    and
                    CTX.LoadConfig
                then

                    CTX.LoadConfig(
                        CTX.ConfigMeta.Name,
                        true
                    )
                end

                ------------------------------------------------
                -- 全部加载完成后再绑定自动保存
                ------------------------------------------------

                if
                    CTX.BindConfigAutoSave
                then

                    CTX.BindConfigAutoSave()
                end

            end
        )

        --------------------------------------------------------
        -- HOME TAB
        --------------------------------------------------------

        pcall(
            function()

                if
                    CTX.Tabs
                    and
                    CTX.Tabs.Home
                    and
                    CTX.Tabs.Home.Show
                then

                    CTX.Tabs.Home:
                        Show()
                end
            end
        )

        --------------------------------------------------------
        -- REFRESH PLAYERS
        --------------------------------------------------------

        pcall(
            function()

                if CTX.RefreshPlayerTargetList then

                    CTX.RefreshPlayerTargetList()
                end
            end
        )

        --------------------------------------------------------
        -- FAVORITES
        --------------------------------------------------------

        pcall(
            function()

                if CTX.RefreshFavorites then

                    CTX.RefreshFavorites()
                end
            end
        )

        --------------------------------------------------------
        -- HISTORY
        --------------------------------------------------------

        pcall(
            function()

                if CTX.RefreshHistory then

                    CTX.RefreshHistory()
                end
            end
        )

        --------------------------------------------------------
        -- LOADING COMPLETE
        --------------------------------------------------------

        if CTX.BootStep then

            CTX.BootStep(
                4,
                "加载完成",
                "CART3R OBSIDIAN CRIMSON V8 已就绪"
            )
        end

        task.delay(
            0.65,

            function()

                if CTX.Unloaded then
                    return
                end

                pcall(
                    function()

                        if CTX.BootLoading then

                            if CTX.BootLoading.SetMessage then

                                CTX.BootLoading:
                                    SetMessage(
                                        "CRIMSON V8 READY"
                                    )
                            end

                            if CTX.BootLoading.SetDescription then

                                CTX.BootLoading:
                                    SetDescription(
                                        "MUSIC V11 • AIM • ESP • WORLD 已加载"
                                    )
                            end
                        end
                    end
                )

                task.wait(
                    0.45
                )

                pcall(
                    function()

                        if CTX.BootLoading then

                            if CTX.BootLoading.Destroy then

                                CTX.BootLoading:
                                    Destroy()

                            elseif CTX.BootLoading.Close then

                                CTX.BootLoading:
                                    Close()
                            end
                        end
                    end
                )
            end
        )

        --------------------------------------------------------
        -- WELCOME
        --------------------------------------------------------

        task.delay(
            1,

            function()

                if CTX.Unloaded then
                    return
                end

                CTX.Notify(
                    "CART3R V8",
                    "OBSIDIAN CRIMSON V8 已加载完成",
                    "sparkles",
                    3
                )
            end
        )

        --------------------------------------------------------
        -- PRINT CAPABILITIES
        --------------------------------------------------------

        local RequestSupported =
            CTX.GetExecutorRequest
            and
            CTX.GetExecutorRequest()
            ~= nil

        local CustomAssetSupported =
            CTX.GetCustomAssetFunction
            and
            CTX.GetCustomAssetFunction()
            ~= nil

        local FileSupported =
            type(writefile)
            ==
            "function"
            and
            type(readfile)
            ==
            "function"
            and
            type(isfile)
            ==
            "function"

        print(
            "\n"
            ..
            "============================================================\n"
            ..
            "           CART3R OBSIDIAN CRIMSON V8 READY\n"
            ..
            "============================================================\n"
            ..
            " Music Backend : Piped Multi-Instance V11\n"
            ..
            " Cache Folder  : "
            ..
            tostring(
                CTX.MUSIC_CACHE_FOLDER
            )
            ..
            "\n"
            ..
            " Active API    : "
            ..
            tostring(
                CTX.MusicState
                and
                CTX.MusicState.CurrentInstance
                or
                "AUTO"
            )
            ..
            "\n"
            ..
            " HTTP Request  : "
            ..
            tostring(
                RequestSupported
            )
            ..
            "\n"
            ..
            " File System   : "
            ..
            tostring(
                FileSupported
            )
            ..
            "\n"
            ..
            " Custom Asset  : "
            ..
            tostring(
                CustomAssetSupported
            )
            ..
            "\n"
            ..
            " Mobile        : "
            ..
            tostring(
                CTX.IsMobile
            )
            ..
            "\n"
            ..
            " Aim FOV Boot  : HIDDEN\n"
            ..
            "============================================================"
        )
    end
)

--============================================================
-- GLOBAL ERROR REPORT
--============================================================

if CTX.Failed then

    warn(
        "[CART3R] V8 启动过程中有模块加载失败"
    )

else

    print(
        "[CART3R] 所有模块加载完成"
    )
end

--============================================================
--               CART3R OBSIDIAN CRIMSON
--                       V8 END
--============================================================