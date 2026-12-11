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

    function emitForcats(df_id, vars_id, sfx_id, out_name, fn_expr) {
        var df = getValue(df_id);
        var raw_vars = getValue(vars_id);
        if (!raw_vars) return;
        var sfx = cleanStr(getValue(sfx_id));

        if (!df || df === '') {
            var single_vec = raw_vars.split('\n').filter(Boolean)[0];
            echo(out_name + ' <- ' + fn_expr.replace('__FCT__', single_vec) + '\n');
        } else {
            var cols = raw_vars.split('\n').map(parseVar).filter(Boolean);
            if (cols.length === 0) return;
            var cols_r = 'c(' + cols.map(function(c){ return '"' + c + '"'; }).join(', ') + ')';

            echo(out_name + ' <- as.data.frame(' + df + ')\n');
            echo('for (col_nm in ' + cols_r + ') {\n');
            echo('  out_col <- if ("' + sfx + '" != "") paste0(col_nm, "' + sfx + '") else col_nm\n');
            echo('  ' + out_name + '[[out_col]] <- ' + fn_expr.replace('__FCT__', out_name + '[[col_nm]]') + '\n');
            echo('}\n');
        }
    }
  



function preprocess(is_preview){
	// add requirements etc. here
	echo("require(forcats)\n");
}

function calculate(is_preview){
	// read in variables from dialog


	// the R code to be evaluated

    var levels = getValue("relevel_levels");
    if (levels) {
      var fn = "forcats::fct_relevel(__FCT__, " + levels + ")";
      emitForcats("relevel_df", "relevel_factor", "relevel_sfx", "factor.releveled", fn);
    }
  
}

function printout(is_preview){
	// printout the results
	new Header(i18n("Manually Relevel results")).print();
{
        var save_name = getValue("relevel_save_obj.objectname");
        echo("rk.header(\"Factor releveled and saved as: " + save_name + "\", level=3);\n");
    }
  
	//// save result object
	// read in saveobject variables
	var relevelSaveObj = getValue("relevel_save_obj");
	var relevelSaveObjActive = getValue("relevel_save_obj.active");
	var relevelSaveObjParent = getValue("relevel_save_obj.parent");
	// assign object to chosen environment
	if(relevelSaveObjActive) {
		echo(".GlobalEnv$" + relevelSaveObj + " <- factor.releveled\n");
	}

}

