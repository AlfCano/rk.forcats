// this code was generated using the rkwarddev package.
// perhaps don't make changes here, but in the rkwarddev script instead!

// define variables globally
    function cleanStr(val) {
        if(!val) return '';
        return val.replace(/\\/g, '\\\\').replace(/'/g, "\\'").replace(/"/g, '\\"');
    }

    function parseVar(fullPath) {
        if (!fullPath) return '';
        var raw_col = '';
        if (fullPath.indexOf('[[') > -1) {
            var parts = fullPath.split('[[');
            var inner = parts[1].replace(']]', '');
            raw_col = inner.replace(/["']/g, '');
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
            echo('require(forcats)\n');
        }

        if (!df || df === '') {
            var single_vec = raw_vars.split('\n').filter(Boolean)[0];
            if (is_preview) {
                echo('preview_vec <- ' + fn_expr.replace('__FCT__', single_vec) + '\n');
                echo('preview_data <- head(data.frame(result = preview_vec), 50)\n');
            } else {
                echo(out_name + ' <- ' + fn_expr.replace('__FCT__', single_vec) + '\n');
            }
        } else {
            var cols = raw_vars.split('\n').map(parseVar).filter(Boolean);
            if (cols.length === 0) return;
            var cols_r = 'c(' + cols.map(function(c){ return '"' + c + '"'; }).join(', ') + ')';

            echo(out_name + ' <- as.data.frame(' + df + ')\n');
            echo('for (col_nm in ' + cols_r + ') {\n');
            echo('  out_col <- if ("' + sfx + '" != "") paste0(col_nm, "' + sfx + '") else col_nm\n');
            echo('  ' + out_name + '[[out_col]] <- ' + fn_expr.replace('__FCT__', out_name + '[[col_nm]]') + '\n');
            echo('}\n');
            if (is_preview) {
                echo('preview_cols <- if ("' + sfx + '" != "") c(' + cols_r + ', paste0(' + cols_r + ', "' + sfx + '")) else ' + cols_r + '\n');
                echo(out_name + ' <- head(' + out_name + '[, unique(preview_cols), drop = FALSE], 50)\n');
            }
        }
    }
  

function preview(){
	
      var df = getValue("reorder_df");
      var x_raw = getValue("reorder_x");
      var y_raw = getValue("reorder_y");
      var use_reorder2 = (getValue("reorder_func_cbox") == "1" && y_raw !== "");

      var x_arg = (df !== "") ? ("preview_data[[\"" + parseVar(x_raw) + "\"]]") : x_raw;
      var y_arg = (df !== "") ? ("preview_data[[\"" + parseVar(y_raw) + "\"]]") : y_raw;

      var fn = use_reorder2
        ? ("forcats::fct_reorder2(__FCT__, " + x_arg + ", " + y_arg + ")")
        : ("forcats::fct_reorder(__FCT__, " + x_arg + ")");

      emitForcats("reorder_df", "reorder_factor", "reorder_sfx", "preview_data", fn, true);
    
}

function preprocess(is_preview){
	// add requirements etc. here
	if(is_preview) {
		echo("if(!base::require(forcats)){stop(" + i18n("Preview not available, because package forcats is not installed or cannot be loaded.") + ")}\n");
	} else {
		echo("require(forcats)\n");
	}
}

function calculate(is_preview){
	// read in variables from dialog


	// the R code to be evaluated

      var df = getValue("reorder_df");
      var x_raw = getValue("reorder_x");
      var y_raw = getValue("reorder_y");
      var use_reorder2 = (getValue("reorder_func_cbox") == "1" && y_raw !== "");

      var x_arg = (df !== "") ? ("factor.reordered.byvar[[\"" + parseVar(x_raw) + "\"]]") : x_raw;
      var y_arg = (df !== "") ? ("factor.reordered.byvar[[\"" + parseVar(y_raw) + "\"]]") : y_raw;

      var fn = use_reorder2
        ? ("forcats::fct_reorder2(__FCT__, " + x_arg + ", " + y_arg + ")")
        : ("forcats::fct_reorder(__FCT__, " + x_arg + ")");

      emitForcats("reorder_df", "reorder_factor", "reorder_sfx", "factor.reordered.byvar", fn, false);
    
}

function printout(is_preview){
	// read in variables from dialog


	// printout the results
	if(!is_preview) {
		new Header(i18n("Reorder by Other Variable results")).print();	
	}{
        var save_name = getValue("reorder_save_obj.objectname");
        echo("rk.header(\"Factor reordered and saved as: " + save_name + "\", level=3);\n");
    }
  
	if(!is_preview) {
		//// save result object
		// read in saveobject variables
		var reorderSaveObj = getValue("reorder_save_obj");
		var reorderSaveObjActive = getValue("reorder_save_obj.active");
		var reorderSaveObjParent = getValue("reorder_save_obj.parent");
		// assign object to chosen environment
		if(reorderSaveObjActive) {
			echo(".GlobalEnv$" + reorderSaveObj + " <- factor.reordered.byvar\n");
		}	
	}

}

