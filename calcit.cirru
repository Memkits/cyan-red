
{}
  :about "|Machine-generated snapshot. Do not edit directly — changes will be overwritten. Use `calcit query` to inspect and `calcit edit`/`calcit tree` to modify. Run `calcit docs agents --contract` before mutations; use `--full` for first orientation or changed contract digest. Manual edits must follow format and schema conventions, then run `calcit edit format`."
  :package |app
  :entries $ {} $ :default
    {} (:init-fn 'app.main/main!) (:reload-fn 'app.main/reload!) (:target :browser)
      :modules $ []
      :type-slots $ {} $ :dispatch-op 'app.schema/Op
  :files $ {}
    'app.comp.container $ %{} 'FileEntry
      :defs $ {}
        'CanvasContextHost $ %{} 'CodeEntry
          :code $ quote $ deftrait CanvasContextHost (:fill-style 'String) (:stroke-style 'String)
            .clear-rect! $ Fn app.comp.container/CanvasContextHost Number Number Number Number $ -> Unit
            .move-to! $ Fn app.comp.container/CanvasContextHost Number Number $ -> Unit
            .rect! $ Fn app.comp.container/CanvasContextHost Number Number Number Number $ -> Unit
            .stroke! $ Fn app.comp.container/CanvasContextHost $ -> Unit
            .fill! $ Fn app.comp.container/CanvasContextHost $ -> Unit
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
            :names $ {} (:clear-rect! |clearRect) (:fill! |fill) (:fill-style |fillStyle) (:move-to! |moveTo) (:rect! |rect) (:stroke! |stroke) (:stroke-style |strokeStyle)
            :writable $ #{} :fill-style :stroke-style
          :schema $ quote Trait
        'CanvasElementHost $ %{} 'CodeEntry
          :code $ quote $ deftrait CanvasElementHost (:offset-width 'Number) (:offset-height 'Number) (:width 'Number) (:height 'Number)
            .get-context $ Fn app.comp.container/CanvasElementHost String $ -> (JsNullish JsObject)
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
            :names $ {} (:get-context |getContext) (:height |height) (:offset-height |offsetHeight) (:offset-width |offsetWidth) (:width |width)
            :writable $ #{} :height :width
          :schema $ quote Trait
        'comp-codearea $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-codearea (states)
            let
                state-branch $ decode-map-as states $ Map Dynamic Dynamic
                cursor $ decode-map-as
                  .unwrap $ &map:get state-branch :cursor
                  List respo.schema/CoordKey
                state $ match (&map:get state-branch :data)
                  (:some value)
                    decode-map-as value $ Map Tag String
                  (:none)
                    {} $ :content |
                content $ decode-map-as
                  .unwrap $ get state :content
                  , 'String
              [] (effect-code)
                textarea $ {} (:value content) (:placeholder |Content)
                  :style $ .merge ui/expand ui/textarea $ {} (:font-family ui/font-code)
                  :on-input $ fn (e d!)
                    fn-type $ Fn respo.schema/RespoEvent
                      Fn app.schema/Op $ -> Unit
                      -> Unit
                    d! $ app.schema/Op :states cursor $ assoc state :content (event-value e)
                  :on-keydown $ fn (e d!)
                    fn-type $ Fn respo.schema/RespoEvent
                      Fn app.schema/Op $ -> Unit
                      -> Unit
                    when (submit-shortcut? e)
                      d! $ app.schema/Op :ops $ match (.parse-cirru-list content)
                        (:ok parsed)
                          decode-map-as parsed $ List $ List app.schema/CirruNode
                        (:err message) (raise message)
                    , &unit
          :schema $ quote $ Fn Branch (-> respo.schema/Component) (:generics Branch) (:features :js-ffi) (:open :decode)
        'comp-container $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-container (reel on-control!)
            let
                store $ :store reel
                states store.:states
                ops store.:ops
              div
                {} $ :style $ .merge ui/global ui/fullscreen ui/row
                div
                  {} $ :style $ .merge ui/expand ui/column
                  div ({}) (<> |TODO)
                  comp-codearea $ >> states :code
                comp-draw ops
                if dev?
                  Some $ comp-typed-reel (>> states :reel) reel ({}) on-control!
                  , None
          :schema $ quote $ Fn (reel.typed/State app.schema/Op app.schema/Store)
            Fn reel.typed/Control (-> Unit) (:features :io :state)
            -> respo.schema/Component
            :features :io :js-ffi :state
        'comp-draw $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-draw (ops)
            [] (draw-effect ops)
              create-element :canvas $ {} $ :style ui/expand
          :schema $ quote $ Fn
            List $ List app.schema/CirruNode
            -> respo.schema/Component
        'draw-effect $ %{} 'CodeEntry
          :code $ quote $ defeffect draw-effect (ops) (action el at?)
            when
              or (= action :mount) (= action :update)
              let
                  element $ js-cast el CanvasElementHost
                  ctx $ js-cast (.get-context element |2d) CanvasContextHost
                  w $ element :offset-width
                  h $ element :offset-height
                calcit.js/js-set element :width w
                calcit.js/js-set element :height h
                .clear-rect! ctx 0 0 w h
                calcit.js/js-set ctx :fill-style $ hsl 200 80 80
                calcit.js/js-set ctx :stroke-style |red
                .move-to! ctx 10 10
                .rect! ctx 40 40 80 80
                .stroke! ctx
                .fill! ctx
          :schema $ quote $ Fn
            List $ List app.schema/CirruNode
            -> respo.schema/Effect
            :features :js-ffi
        'effect-code $ %{} 'CodeEntry
          :code $ quote $ defeffect effect-code () (action el at?)
            ; when (= action :mount) (codearea el)
            , &unit
          :schema $ quote $ Fn (-> respo.schema/Effect)
        'event-value $ %{} 'CodeEntry
          :code $ quote $ defn event-value (event)
            decode-map-as (:value event) 'String
          :schema $ quote $ Fn respo.schema/RespoEvent (-> String)
        'submit-shortcut? $ %{} 'CodeEntry
          :code $ quote $ defn submit-shortcut? (event)
            let
                meta $ :meta? event
                key $ :key event
              match (try-decode-map-as meta Bool)
                (:ok checked-meta)
                  if checked-meta
                    match (try-decode-map-as key String)
                      (:ok checked-key)
                        if (= |Enter checked-key)
                          do
                            .prevent-default! $ :event event
                            , true
                          , false
                      (:err _) false
                    , false
                (:err _) false
          :schema $ quote $ Fn respo.schema/RespoEvent (-> Bool) (:features :js-ffi)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.comp.container $ :require (respo-ui.core :as ui)
          respo-ui.core :refer $ hsl
          respo.core :refer $ defcomp defeffect <> >> div button textarea span input create-element
          respo.comp.space :refer $ =<
          app.config :refer $ dev?
          |@mvc-works/codearea :refer $ codearea
          reel.comp.reel :refer $ comp-typed-reel
    'app.config $ %{} 'FileEntry
      :defs $ {}
        'dev? $ %{} 'CodeEntry
          :code $ quote $ def dev?
            = |dev $ .unwrap-or (get-env |mode) |release
          :schema $ quote Bool
        'site $ %{} 'CodeEntry
          :code $ quote $ def site
            {} $ :storage-key |workflow
          :schema $ quote $ Map Tag String
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.config
    'app.main $ %{} 'FileEntry
      :defs $ {}
        '*reel $ %{} 'CodeEntry
          :code $ quote $ defref *reel (typed/new-reel schema/store)
          :schema $ quote $ Ref (typed/State schema/Op schema/Store)
        'dispatch! $ %{} 'CodeEntry
          :code $ quote $ defn dispatch! (op)
            when config/dev? $ println |Dispatch: op
            dispatch-resolved! op
          :schema $ quote $ Fn schema/Op (-> Unit) (:features :io :state)
        'dispatch-resolved! $ %{} 'CodeEntry
          :code $ quote $ defn dispatch-resolved! (op)
            reset! *reel $ match op
              (reel.typed/Control control) (typed/apply-control updater @*reel control)
              (app.schema/Op action)
                typed/record-op updater @*reel action (generate-id!) (host/now-ms)
            render-app!
            , &unit
          :schema $ quote $ Fn schema/ResolvedOp (-> Unit) (:features :io :js-ffi :state)
        'main! $ %{} 'CodeEntry
          :code $ quote $ defn main! ()
            if config/dev? $ calcit.js/load-console-formatter!
            println "|Running mode:" $ if config/dev? |dev |release
            match
              storage-get $ .unwrap $ get config/site :storage-key
              (:some raw)
                do
                  dispatch-resolved! $ schema/Op :hydrate-storage $ app.schema/read-stored-store raw
                  , &unit
              (:none) &unit
            render-app!
            listen-devtools! |k on-control!
            add-event-listener! |beforeunload $ fn (_) (persist-storage!)
            repeat! 60 persist-storage!
            println "|App started."
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'mount-target $ %{} 'CodeEntry
          :code $ quote $ def mount-target
            .unwrap $ respo.ffi.browser/query-selector |.app
          :schema $ quote respo.dom/DomElement
        'on-control! $ %{} 'CodeEntry
          :code $ quote $ defn on-control! (control)
            when config/dev? $ println |Dispatch: control
            dispatch-resolved! control
          :schema $ quote $ Fn typed/Control (-> Unit) (:features :io :state)
        'persist-storage! $ %{} 'CodeEntry
          :code $ quote $ defn persist-storage! ()
            storage-set!
              .unwrap $ get config/site :storage-key
              format-cirru-edn $ :store @*reel
          :schema $ quote $ Fn (-> Unit) (:features :state)
        'reload! $ %{} 'CodeEntry
          :code $ quote $ defn reload! ()
            if (js-nullish? build-errors)
              do (clear-cache!)
                reset! *reel $ typed/refresh updater @*reel schema/store
                render-app!
                (js-cast hud! (Fn String String (-> Unit) (:features :io :js-ffi)))
                  , |ok~ |Ok
              (js-cast hud! (Fn String JsObject (-> Unit) (:features :io :js-ffi)))
                , |error build-errors
            , &unit
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'render-app! $ %{} 'CodeEntry
          :code $ quote $ defn render-app! ()
            render-with! mount-target
              fn () $ comp-container @*reel on-control!
              , dispatch!
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'repeat! $ %{} 'CodeEntry
          :code $ quote $ defn repeat! (duration cb)
            set-interval! cb $ * 1000 duration
            , &unit
          :schema $ quote $ Fn Number
            Fn (-> Unit) (:features :state)
            -> Unit
            :features :js-ffi
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.main $ :require
          respo.core :refer $ render-with! clear-cache!
          app.comp.container :refer $ comp-container
          app.updater :refer $ updater
          app.schema :as schema
          reel.util :refer $ listen-devtools!
          app.config :as config
          |./calcit.build-errors :default build-errors
          |bottom-tip :default hud!
          js-ffi.browser :refer $ query-selector add-event-listener! set-interval! storage-get storage-set!
          reel.typed :as typed
          js-ffi.shared :as host
    'app.schema $ %{} 'FileEntry
      :defs $ {}
        'CirruNode $ %{} 'CodeEntry
          :code $ quote $ defunion CirruNode String (List CirruNode)
          :schema $ quote UnionDef
        'Op $ %{} 'CodeEntry
          :code $ quote $ defenum Op
            :states (List respo.schema/CoordKey) respo.schema/StateValue
            :ops $ List $ List app.schema/CirruNode
            :hydrate-storage app.schema/Store
          :schema $ quote EnumDef
        'ResolvedOp $ %{} 'CodeEntry
          :code $ quote $ defunion ResolvedOp Op reel.typed/Control
          :schema $ quote UnionDef
        'Store $ %{} 'CodeEntry
          :code $ quote $ defstruct Store (:states respo.schema/States)
            :ops $ List $ List app.schema/CirruNode
          :schema $ quote StructDef
        'StoredOps $ %{} 'CodeEntry
          :code $ quote $ defunion StoredOps CirruQuote
            List $ List CirruNode
          :schema $ quote UnionDef
        'edn->state-value $ %{} 'CodeEntry
          :code $ quote $ defn edn->state-value (v)
            match v
              (:nil) None
              (:bool b) b
              (:number n) n
              (:string s) s
              (:tag s) (to-tag s)
              (:symbol s) s
              (:list xs) (map xs edn->state-value)
              (:set xs) (map xs edn->state-value)
              (:map m)
                foldl (.to-list m) ({})
                  fn (acc pair)
                    let
                        k $ edn->state-value $ .unwrap (get pair 0)
                        val $ edn->state-value $ .unwrap (get pair 1)
                      assoc acc k val
          :schema $ quote $ Fn EdnValue (-> respo.schema/StateValue)
        'read-ops $ %{} 'CodeEntry
          :code $ quote $ defn read-ops (value)
            match value
              (CirruQuote tree)
                decode-map-as
                  .unwrap $ .to-list tree
                  List $ List CirruNode
              (List nodes) nodes
          :schema $ quote $ Fn StoredOps
            -> $ List $ List CirruNode
        'read-stored-store $ %{} 'CodeEntry
          :code $ quote $ defn read-stored-store (raw)
            match (try-parse-cirru-list raw)
              (:err _) (raise |Expected-Store)
              (:ok forms)
                if
                  not= (count forms) 1
                  raise |Expected-Store
                  let
                      root $ .unwrap $ get forms 0
                    match root
                      (String _) (raise |Expected-Store)
                      (List items)
                        if
                          or
                            < (count items) 2
                            not= (get items 0) (Some |%{})
                            not= (get items 1) (Some |'Store)
                          raise |Expected-Store
                          let
                              entries $ slice items 2
                              parsed $ foldl entries ({})
                                fn (acc entry)
                                  match entry
                                    (String _) (raise |Expected-Store)
                                    (List pair)
                                      if
                                        not= (count pair) 2
                                        raise |Expected-Store
                                        match
                                          .unwrap $ get pair 0
                                          (List _) (raise |Expected-Store)
                                          (String key)
                                            if
                                              or (contains? acc key)
                                                and (not= key |:ops) (not= key |:states)
                                              raise |Expected-Store
                                              assoc acc key $ .unwrap $ get pair 1
                            if
                              not= (count parsed) 2
                              raise |Expected-Store
                              let
                                  ops-node $ .unwrap $ get parsed |:ops
                                  states-node $ .unwrap $ get parsed |:states
                                  ops-text $ format-cirru ([] ops-node) false
                                  states-text $ format-cirru ([] states-node) false
                                  ops-val $ match (try-parse-cirru-edn-as ops-text StoredOps)
                                    (:ok v) (read-ops v)
                                    (:err _) (raise |Expected-Store)
                                  states-val $ match (edn:parse states-text)
                                    (:ok edn)
                                      match edn
                                        (:map m)
                                          foldl (.to-list m) ({})
                                            fn (acc pair)
                                              let
                                                  k $ edn->state-value $ .unwrap (get pair 0)
                                                  val $ edn->state-value $ .unwrap (get pair 1)
                                                assoc acc k val
                                        _ $ raise |Expected-Store
                                    (:err _) (raise |Expected-Store)
                                Store :states states-val :ops ops-val
          :schema $ quote $ Fn String (-> Store) (:open :reflect)
          :tests $ [] $ %{} 'TestEntry (:name |legacy-quote-tree-and-roundtrip)
            :code $ quote $ let
                restored $ read-stored-store "|%{} 'Store\n  :ops $ quote $\n    rect 中文 :a |b (nested 1)\n  :states $ {} $ :cursor ([])\n"
              assert=
                [] $ [] |rect "|中文" |:a ||b $ [] |nested |1
                , restored.:ops
              assert= restored $ read-stored-store $ format-cirru-edn restored
        'store $ %{} 'CodeEntry
          :code $ quote $ def store
            Store :states
              {} $ :cursor $ []
              , :ops $ []
          :schema $ quote Store
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.schema
    'app.updater $ %{} 'FileEntry
      :defs $ {} $ 'updater
        %{} 'CodeEntry
          :code $ quote $ defn updater (store op op-id op-time)
            match op
              (:states cursor data)
                struct-with store $ :states $ respo.core/as-states-map
                  update-state-tree (:states store) cursor data
              (:ops data) (assoc store :ops data)
              (:hydrate-storage data) data
          :schema $ quote $ Fn app.schema/Store app.schema/Op String Number (-> app.schema/Store)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.updater $ :require
          respo.cursor :refer $ update-state-tree
