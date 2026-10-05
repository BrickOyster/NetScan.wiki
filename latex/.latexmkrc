# Wires the 'glossaries' package's acronym list (List of Abbreviations) into latexmk,
# so a plain `latexmk -pdf thesis.tex` regenerates it without a manual makeglossaries step.
add_cus_dep('glo', 'gls', 0, 'run_makeglossaries');
add_cus_dep('acn', 'acr', 0, 'run_makeglossaries');

sub run_makeglossaries {
    my ($base_name, $path) = fileparse($_[0]);
    pushd($path);
    my $return = system('makeglossaries', $base_name);
    popd();
    return $return;
}

push @generated_exts, 'glo', 'gls', 'glg';
push @generated_exts, 'acn', 'acr', 'alg';
# Side-effect files latexmk does not clean by default:
#   ist/xdy     - glossaries index style + sort files
#   nav/snm/vrb - beamer navigation, sidebar outline, fragile-frame verbatim
#   glsdefs     - glossaries cross-run definition cache
# synctex.gz is deliberately NOT cleaned: it is the editor<->PDF position map that
# ctrl-click / reverse-sync depends on, and the VS Code build passes -synctex=1.
# With these, `latexmk -c` leaves .tex, .pdf, .synctex.gz, figures/ and this file.
$clean_ext .= ' %R.ist %R.xdy %R.nav %R.snm %R.vrb %R.glsdefs';
