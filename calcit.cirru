
{}
  :about "|Machine-generated snapshot. Do not edit directly — changes will be overwritten. Use `calcit query` to inspect and `calcit edit`/`calcit tree` to modify. Run `calcit docs agents --contract` before mutations; use `--full` for first orientation or changed contract digest. Manual edits must follow format and schema conventions, then run `calcit edit format`."
  :package |app
  :entries $ {} $ :default
    {} (:description |) (:init-fn 'app.main/main!) (:mode :js) (:reload-fn 'app.main/reload!) (:target :browser)
      :feature-policy $ {}
      :modules $ [] |touch-control/ |respo.calcit/ |triadica-space/ |quaternion/ |js-ffi/
      :type-slots $ {}
  :files $ {}
    'app.comp.container $ %{} 'FileEntry
      :defs $ {}
        'comp-container $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn comp-container ()
            object $ wave-options
          :examples $ []
          :schema $ quote $ Fn (-> triadica.global/SceneTree)
        'wave-options $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn wave-options ()
            triadica.alias/ObjectSpec :draw-mode :line-strip :vertex-shader (inline-shader |wave.vert) :fragment-shader (inline-shader |wave.frag) :points None :indices None :attributes
              Some $ {} $ :idx (range 100000)
              , :packed-attrs None :get-uniforms None :hit-region None
          :examples $ []
          :schema $ quote $ Fn (-> triadica.alias/ObjectSpec)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.container
          :require
            app.config :refer $ inline-shader
            triadica.alias :refer $ object
    'app.config $ %{} 'FileEntry
      :defs $ {} $ 'inline-shader
        %{} 'CodeEntry (:doc |)
          :code $ quote $ defmacro inline-shader (file) (println "|inline shader file:" file)
            read-file $ str |shaders/ file
          :examples $ []
          :schema $ quote $ Macro Syntax
            -> $ Expr String
            :capabilities :fs-read :log
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.config
    'app.main $ %{} 'FileEntry
      :defs $ {}
        '*store $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *store
            SceneStore :states (triadica.global/empty-state-tree) :v None
          :examples $ []
          :schema $ quote $ Ref SceneStore
        'SceneStore $ %{} 'CodeEntry
          :doc "|The template stores a Triadica state tree and an optional cube position."
          :code $ quote $ defstruct SceneStore (:states triadica.global/StateTree)
            :v $ Option Number
          :examples $ []
          :schema $ quote StructDef
        'canvas $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def canvas
            .unwrap $ query-selector |canvas
          :examples $ []
          :schema $ quote js-ffi.browser/DomElementHost
        'dispatch! $ %{} 'CodeEntry
          :doc "|Validate the renderer cursor and decode its payload into the template state tree."
          :code $ quote $ defn dispatch! (op data)
            when dev? $ js/console.log |Dispatch: op data
            let
                store @*store
              match op
                (:state cursor)
                  reset! *store $ assoc store :states $ update-states (:states store) cursor data
                (:action tag)
                  if (= tag :cube-right)
                    match (:v store)
                      (:some value)
                        reset! *store $ assoc store :v $ Some (inc value)
                      (:none) (raise "|cube-right expects numeric :v")
                    js/console.warn "|unknown op" op
            , &unit
          :examples $ []
          :schema $ quote $ Fn triadica.global/DispatchOp Any (-> Unit) (:features :io :js-ffi :state)
        'main! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn main! ()
            if dev? $ calcit.js/load-console-formatter!
            twgl/setDefaults $ calcit.js/&js-object :attribPrefix |a_
            reset-canvas-size! canvas
            let
                context $ .?!getContext canvas |webgl $ calcit.js/&js-object :antialias true
              if (js-present? context)
                reset! *gl-context $ Some context
                raise |WebGL-context-unavailable
            render-app!
            render-control!
            start-control-loop! 10 on-control-event
            add-watch! *store :change $ fn (v _p) (render-app!)
            calcit.js/set! js/window.onresize $ fn (event) (reset-canvas-size! canvas) (render-app!)
            setup-mouse-events! canvas
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'reload! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn reload! ()
            if (js-nullish? build-errors)
              do (remove-watch! *store :change)
                add-watch! *store :change $ fn (v _p) (render-app!)
                replace-control-loop! 10 on-control-event
                calcit.js/set! js/window.onresize $ fn (event) (reset-canvas-size! canvas) (render-app!)
                setup-mouse-events! canvas
                render-app!
                let
                    show-ok! $ js-cast hud! $ Fn String String (-> Unit) (:features :io :js-ffi)
                  show-ok! |ok~ |OK
              let
                  show-err! $ js-cast hud! $ Fn String JsObject (-> Unit) (:features :io :js-ffi)
                show-err! |error build-errors
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'render-app! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn render-app! ()
            load-objects! (comp-container) dispatch!
            paint-canvas!
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.main
          :require (|./calcit.build-errors :default build-errors) (|bottom-tip :default hud!)
            triadica.config :refer $ dev? dpr
            |twgl.js :as twgl
            touch-control.core :refer $ render-control! start-control-loop! replace-control-loop!
            triadica.core :refer $ on-control-event load-objects! paint-canvas! setup-mouse-events! reset-canvas-size! update-states
            triadica.global :refer $ *gl-context
            app.comp.container :refer $ comp-container
            js-ffi.browser :refer $ query-selector
