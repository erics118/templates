# omit the pdf trailer /ID, which otherwise depends on where the pdf is built
$pre_tex_code = '\pdftrailerid{}';
$pdflatex = 'pdflatex %O %P';
# hidden folder for aux files, kept out of finder
$aux_dir = '.latex-aux';
# pin the pdf's embedded dates, which otherwise change on every build
$ENV{SOURCE_DATE_EPOCH} = 0;
# build a pdf when no output flag is given, instead of a dvi
$pdf_mode = 1;
