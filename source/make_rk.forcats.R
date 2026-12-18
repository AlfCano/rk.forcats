local({
  # =========================================================================================
  # Package Definition and Metadata
  # =========================================================================================
  require(rkwarddev)
  rkwarddev.required("0.08-1")

  package_about <- rk.XML.about(
    name = "rk.forcats",
    author = person(
      given = "Alfonso",
      family = "Cano",
      email = "alfonso.cano@correo.buap.mx",
      role = c("aut", "cre")
    ),
    about = list(
      desc = "An RKWard plugin package for factor manipulation using the 'forcats' library.",
      version = "0.2.1",
      url = "https://github.com/AlfCano/rk.forcats",
      license = "GPL (>= 3)"
    )
  )

  js_helpers <- "
    function cleanStr(val) {
        if(!val) return '';
        return val.replace(/\\\\/g, '\\\\\\\\').replace(/'/g, \"\\\\'\").replace(/\"/g, '\\\\\"');
    }

    function parseVar(fullPath) {
        if (!fullPath) return '';
        var raw_col = '';
        if (fullPath.indexOf('[[') > -1) {
            var parts = fullPath.split('[[');
            var inner = parts[1].replace(']]', '');
            raw_col = inner.replace(/[\"']/g, '');
        } else if (fullPath.indexOf('$') > -1) {
            raw_col = fullPath.split('$')[1];
        } else {
            raw_col = fullPath;
        }
        return raw_col;
    }

    function emitForcats(df_id, vars_id, sfx_id, out_name, fn_expr, is_preview) {
        var df = getValue(df_id);
        var raw_vars = getValue(vars_id);
        if (!raw_vars) return;
        var sfx = cleanStr(getValue(sfx_id));

        if (is_preview) {
            echo('require(forcats)\\n');
        }

        if (!df || df === '') {
            var single_vec = raw_vars.split('\\n').filter(Boolean)[0];
            if (is_preview) {
                echo('preview_vec <- ' + fn_expr.replace('__FCT__', single_vec) + '\\n');
                echo('preview_data <- head(data.frame(result = preview_vec), 50)\\n');
            } else {
                echo(out_name + ' <- ' + fn_expr.replace('__FCT__', single_vec) + '\\n');
            }
        } else {
            var cols = raw_vars.split('\\n').map(parseVar).filter(Boolean);
            if (cols.length === 0) return;
            var cols_r = 'c(' + cols.map(function(c){ return '\"' + c + '\"'; }).join(', ') + ')';

            echo(out_name + ' <- as.data.frame(' + df + ')\\n');
            echo('for (col_nm in ' + cols_r + ') {\\n');
            echo('  out_col <- if (\"' + sfx + '\" != \"\") paste0(col_nm, \"' + sfx + '\") else col_nm\\n');
            echo('  ' + out_name + '[[out_col]] <- ' + fn_expr.replace('__FCT__', out_name + '[[col_nm]]') + '\\n');
            echo('}\\n');
            if (is_preview) {
                echo('preview_cols <- if (\"' + sfx + '\" != \"\") c(' + cols_r + ', paste0(' + cols_r + ', \"' + sfx + '\")) else ' + cols_r + '\\n');
                echo(out_name + ' <- head(' + out_name + '[, unique(preview_cols), drop = FALSE], 50)\\n');
            }
        }
    }
  "

  # =========================================================================================
  # Main Plugin: Reorder Factor Levels (Simple)
  # =========================================================================================

  main_selector <- rk.XML.varselector(id.name = "main_selector")
  main_df <- rk.XML.varslot(label = "Data Frame (Optional, for Batch & Auto-Focus)", source = "main_selector", classes = "data.frame", required = FALSE, id.name = "main_df")
  main_factor_slot <- rk.XML.varslot(label = "Factor variable(s) or vector", source = "main_selector", multi = TRUE, required = TRUE, id.name = "main_factor")
  main_sfx <- rk.XML.input(label = "New column suffix (Blank = overwrite, batch only)", id.name = "main_sfx")

  main_dropdown <- rk.XML.dropdown(label="Reordering Method", options=list(
    "By frequency" = list(val="fct_infreq", chk=TRUE),
    "By order of appearance" = list(val="fct_inorder"),
    "By numeric value of levels" = list(val="fct_inseq"),
    "Reverse order" = list(val="fct_rev")
  ), id.name="main_func_dropdown")

  main_save_object <- rk.XML.saveobj(label = "Save result as", chk = TRUE, initial = "factor.reordered", id.name = "main_save_obj")

  main_dialog_content <- rk.XML.dialog(
    label = "Reorder Factor Levels by Property",
    child = rk.XML.row(
      main_selector,
      rk.XML.col(main_df, main_factor_slot, main_dropdown, main_sfx, rk.XML.preview(mode = "data", id.name = "main_preview"), main_save_object)
    )
  )

  logic_main <- rk.XML.logic(
    rk.XML.connect(governor = main_df, get = "available", client = main_selector, set = "root")
  )

  js_calc_main <- "
    var fn = 'forcats::' + getValue('main_func_dropdown') + '(__FCT__)';
    emitForcats('main_df', 'main_factor', 'main_sfx', 'factor.reordered', fn, false);
  "
  js_prev_main <- "
    var fn = 'forcats::' + getValue('main_func_dropdown') + '(__FCT__)';
    emitForcats('main_df', 'main_factor', 'main_sfx', 'preview_data', fn, true);
  "

  help_main <- rk.rkh.doc(
    title = rk.rkh.title(text = "Reorder Factor Levels by Property"),
    summary = rk.rkh.summary(text = "Reorders factor levels of a standalone vector or multiple columns in a data frame (batch) based on properties such as frequency or order of appearance."),
    usage = rk.rkh.usage(text = "For a single vector, leave Data Frame empty and pick the vector. For batch mode with Auto-Focus, select a Data Frame first, choose one or more factor columns, pick a reordering method, and optionally enter a suffix for new columns (leave blank to overwrite).")
  )

  js_print_main <- '{
        var save_name = getValue("main_save_obj.objectname");
        var header_cmd = "rk.header(\\"Factor reordered and saved as: " + save_name + "\\", level=3);\\n";
        echo(header_cmd);
    }
  '

  # =========================================================================================
  # Component 1: Reorder by Another Variable (fct_reorder/fct_reorder2)
  # =========================================================================================
  reorder_selector <- rk.XML.varselector(id.name = "reorder_selector")
  reorder_df <- rk.XML.varslot(label = "Data Frame (Optional, for Batch & Auto-Focus)", source = "reorder_selector", classes = "data.frame", required = FALSE, id.name = "reorder_df")
  reorder_factor_slot <- rk.XML.varslot(label = "Factor variable(s) to reorder (f)", source = "reorder_selector", multi = TRUE, required = TRUE, id.name = "reorder_factor")
  reorder_x_slot <- rk.XML.varslot(label = "Variable to order by (.x)", source = "reorder_selector", required = TRUE, id.name = "reorder_x")
  reorder_y_slot <- rk.XML.varslot(label = "Second variable (.y, for fct_reorder2)", source = "reorder_selector", id.name = "reorder_y")
  reorder_func_cbox <- rk.XML.cbox(label="Use two variables (fct_reorder2)", value="1", id.name="reorder_func_cbox")
  reorder_sfx <- rk.XML.input(label = "New column suffix (Blank = overwrite, batch only)", id.name = "reorder_sfx")
  reorder_save_object <- rk.XML.saveobj(label = "Save result as", chk = TRUE, initial = "factor.reordered.byvar", id.name = "reorder_save_obj")

  reorder_dialog <- rk.XML.dialog(
    label = "Reorder Factor by Other Variables",
    child = rk.XML.row(
      reorder_selector,
      rk.XML.col(reorder_df, reorder_factor_slot, reorder_x_slot, reorder_y_slot, reorder_func_cbox, reorder_sfx, rk.XML.preview(mode = "data", id.name = "reorder_preview"), reorder_save_object)
    )
  )

  logic_reorder <- rk.XML.logic(
    rk.XML.connect(governor = reorder_df, get = "available", client = reorder_selector, set = "root")
  )

  make_js_reorder <- function(is_preview = FALSE) {
    out_obj <- if (is_preview) "preview_data" else "factor.reordered.byvar"
    prev_flag <- if (is_preview) "true" else "false"
    paste0('
      var df = getValue("reorder_df");
      var x_raw = getValue("reorder_x");
      var y_raw = getValue("reorder_y");
      var use_reorder2 = (getValue("reorder_func_cbox") == "1" && y_raw !== "");

      var x_arg = (df !== "") ? ("', out_obj, '[[\\"" + parseVar(x_raw) + "\\"]]") : x_raw;
      var y_arg = (df !== "") ? ("', out_obj, '[[\\"" + parseVar(y_raw) + "\\"]]") : y_raw;

      var fn = use_reorder2
        ? ("forcats::fct_reorder2(__FCT__, " + x_arg + ", " + y_arg + ")")
        : ("forcats::fct_reorder(__FCT__, " + x_arg + ")");

      emitForcats("reorder_df", "reorder_factor", "reorder_sfx", "', out_obj, '", fn, ', prev_flag, ');
    ')
  }

  js_print_reorder <- '{
        var save_name = getValue("reorder_save_obj.objectname");
        echo("rk.header(\\"Factor reordered and saved as: " + save_name + "\\", level=3);\\n");
    }
  '

  reorder_component <- rk.plugin.component(
      "Reorder by Other Variable",
      xml = list(dialog = reorder_dialog, logic = logic_reorder),
      js = list(require="forcats", globals = js_helpers, calculate = make_js_reorder(FALSE), preview = make_js_reorder(TRUE), printout = js_print_reorder),
      # CORRECTED: "Data" -> "data"
      hierarchy = list("data", "Factor Tools (forcats)")
  )

  # =========================================================================================
  # Component 2: Manually Relevel (fct_relevel)
  # =========================================================================================

  relevel_selector <- rk.XML.varselector(id.name = "relevel_selector")
  relevel_df <- rk.XML.varslot(label = "Data Frame (Optional, for Batch & Auto-Focus)", source = "relevel_selector", classes = "data.frame", required = FALSE, id.name = "relevel_df")
  relevel_factor_slot <- rk.XML.varslot(label = "Factor variable(s) or vector", source = "relevel_selector", multi = TRUE, required = TRUE, id.name = "relevel_factor")
  relevel_input <- rk.XML.input(label = "Levels to move to front (e.g., c('b', 'c'))", id.name="relevel_levels")
  relevel_sfx <- rk.XML.input(label = "New column suffix (Blank = overwrite, batch only)", id.name = "relevel_sfx")
  relevel_save_object <- rk.XML.saveobj(label = "Save result as", chk = TRUE, initial = "factor.releveled", id.name = "relevel_save_obj")

  relevel_dialog <- rk.XML.dialog(
    label = "Manually Relevel Factor",
    child = rk.XML.row(
      relevel_selector,
      rk.XML.col(relevel_df, relevel_factor_slot, relevel_input, relevel_sfx, rk.XML.preview(mode = "data", id.name = "relevel_preview"), relevel_save_object)
    )
  )

  logic_relevel <- rk.XML.logic(
    rk.XML.connect(governor = relevel_df, get = "available", client = relevel_selector, set = "root")
  )

  js_calc_relevel <- '
    var levels = getValue("relevel_levels");
    if (levels) {
      var fn = "forcats::fct_relevel(__FCT__, " + levels + ")";
      emitForcats("relevel_df", "relevel_factor", "relevel_sfx", "factor.releveled", fn, false);
    }
  '

  js_prev_relevel <- '
    var levels = getValue("relevel_levels");
    if (levels) {
      var fn = "forcats::fct_relevel(__FCT__, " + levels + ")";
      emitForcats("relevel_df", "relevel_factor", "relevel_sfx", "preview_data", fn, true);
    }
  '

  js_print_relevel <- '{
        var save_name = getValue("relevel_save_obj.objectname");
        echo("rk.header(\\"Factor releveled and saved as: " + save_name + "\\", level=3);\\n");
    }
  '

  relevel_component <- rk.plugin.component(
      "Manually Relevel",
      xml = list(dialog = relevel_dialog, logic = logic_relevel),
      js = list(require="forcats", globals = js_helpers, calculate = js_calc_relevel, preview = js_prev_relevel, printout = js_print_relevel),
      # CORRECTED: "Data" -> "data"
      hierarchy = list("data", "Factor Tools (forcats)")
  )

  # =========================================================================================
  # Component 3: Shift and Shuffle
  # =========================================================================================

  shift_selector <- rk.XML.varselector(id.name = "shift_selector")
  shift_df <- rk.XML.varslot(label = "Data Frame (Optional, for Batch & Auto-Focus)", source = "shift_selector", classes = "data.frame", required = FALSE, id.name = "shift_df")
  shift_factor_slot <- rk.XML.varslot(label = "Factor variable(s) or vector", source = "shift_selector", multi = TRUE, required = TRUE, id.name = "shift_factor")
  shift_func_dropdown <- rk.XML.dropdown(label="Function", options=list("Cycle levels (fct_shift)"=list(val="fct_shift", chk=TRUE), "Randomly shuffle levels (fct_shuffle)"=list(val="fct_shuffle")), id.name="shift_func")
  shift_n_spinbox <- rk.XML.spinbox(label="Number of positions to shift (n)", initial=1, id.name="shift_n")
  shift_sfx <- rk.XML.input(label = "New column suffix (Blank = overwrite, batch only)", id.name = "shift_sfx")
  shift_save_object <- rk.XML.saveobj(label = "Save result as", chk = TRUE, initial = "factor.shifted", id.name = "shift_save_obj")

  shift_dialog <- rk.XML.dialog(
    label = "Shift or Shuffle Factor Levels",
    child = rk.XML.row(
      shift_selector,
      rk.XML.col(shift_df, shift_factor_slot, shift_func_dropdown, shift_n_spinbox, shift_sfx, rk.XML.preview(mode = "data", id.name = "shift_preview"), shift_save_object)
    )
  )

  logic_shift <- rk.XML.logic(
    rk.XML.connect(governor = shift_df, get = "available", client = shift_selector, set = "root")
  )

  js_calc_shift <- '
    var func = getValue("shift_func");
    var n = getValue("shift_n");
    var fn = (func == "fct_shift") ? ("forcats::fct_shift(__FCT__, n = " + n + ")") : "forcats::fct_shuffle(__FCT__)";
    emitForcats("shift_df", "shift_factor", "shift_sfx", "factor.shifted", fn, false);
  '
  js_prev_shift <- '
    var func = getValue("shift_func");
    var n = getValue("shift_n");
    var fn = (func == "fct_shift") ? ("forcats::fct_shift(__FCT__, n = " + n + ")") : "forcats::fct_shuffle(__FCT__)";
    emitForcats("shift_df", "shift_factor", "shift_sfx", "preview_data", fn, true);
  '

  js_print_shift <- '{
          var save_name = getValue("shift_save_obj.objectname");
        echo("rk.header(\\"Factor modified and saved as: " + save_name + "\\", level=3);\\n");
    }
  '

  shift_component <- rk.plugin.component(
      "Shift or Shuffle Levels",
      xml = list(dialog = shift_dialog, logic = logic_shift),
      js = list(require="forcats", globals = js_helpers, calculate = js_calc_shift, preview = js_prev_shift, printout = js_print_shift),
      # CORRECTED: "Data" -> "data"
      hierarchy = list("data", "Factor Tools (forcats)")
  )

  # =========================================================================================
  # Component 4: Drop Unused Levels (fct_drop)
  # =========================================================================================

  drop_selector <- rk.XML.varselector(id.name = "drop_selector")
  drop_df <- rk.XML.varslot(label = "Data Frame (Optional, for Batch & Auto-Focus)", source = "drop_selector", classes = "data.frame", required = FALSE, id.name = "drop_df")
  drop_factor_slot <- rk.XML.varslot(label = "Factor variable(s) or vector", source = "drop_selector", multi = TRUE, required = TRUE, id.name = "drop_factor")
  drop_sfx <- rk.XML.input(label = "New column suffix (Blank = overwrite, batch only)", id.name = "drop_sfx")
  drop_save_object <- rk.XML.saveobj(label = "Save result as", chk = TRUE, initial = "factor.dropped", id.name = "drop_save_obj")

  drop_dialog <- rk.XML.dialog(
    label = "Drop Unused Factor Levels",
    child = rk.XML.row(
      drop_selector,
      rk.XML.col(drop_df, drop_factor_slot, drop_sfx, rk.XML.preview(mode = "data", id.name = "drop_preview"), drop_save_object)
    )
  )

  logic_drop <- rk.XML.logic(
    rk.XML.connect(governor = drop_df, get = "available", client = drop_selector, set = "root")
  )

  js_calc_drop <- '
    emitForcats("drop_df", "drop_factor", "drop_sfx", "factor.dropped", "forcats::fct_drop(__FCT__)", false);
  '
  js_prev_drop <- '
    emitForcats("drop_df", "drop_factor", "drop_sfx", "preview_data", "forcats::fct_drop(__FCT__)", true);
  '

  js_print_drop <- '{
    var save_name = getValue("drop_save_obj.objectname");
      echo("rk.header(\\"Factor modified and saved as: " + save_name + "\\", level=3);\\n");
    }
  '

  drop_component <- rk.plugin.component(
      "Drop Unused Levels",
      xml = list(dialog = drop_dialog, logic = logic_drop),
      js = list(require="forcats", globals = js_helpers, calculate = js_calc_drop, preview = js_prev_drop, printout = js_print_drop),      # CORRECTED: "Data" -> "data"
      hierarchy = list("data", "Factor Tools (forcats)")
  )

  # =========================================================================================
  # Final Plugin Skeleton Call
  # =========================================================================================
  rk.plugin.skeleton(
    about = package_about,
    path = ".",
    xml = list(dialog = main_dialog_content, logic = logic_main),
    js = list(
      require = "forcats",
      globals = js_helpers,
      calculate = js_calc_main,
      preview = js_prev_main,
      printout = js_print_main
    ),
    rkh = list(help = help_main),
    components = list(reorder_component, relevel_component, shift_component, drop_component),
    pluginmap = list(
        name = "Reorder by Property",
        # CORRECTED: "Data" -> "data"
        hierarchy = list("data", "Factor Tools (forcats)")
    ),
    create = c("pmap", "xml", "js", "desc", "rkh"),
    load = TRUE,
    overwrite = TRUE,
    show = FALSE
  )

  cat("\nPlugin package 'rk.forcats' with 5 plugins generated.\n\nTo complete installation:\n\n")
  cat("  rk.updatePluginMessages(plugin.dir=\"rk.forcats\")\n\n")
  cat("  devtools::install(\"rk.forcats\")\n")
})
