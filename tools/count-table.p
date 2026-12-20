;;; tools/count-table.p -- the counting table, for a native speaker to check.
;;;
;;;     poplog basepop11 tools/count-table.p < /dev/null > count-table.md
;;;
;;; Prints, for every counter in count.p, each number a learner will be
;;; asked (the counter's practice range, plus 100 and 1000 where the
;;; counter goes that far), its taught reading and every other reading
;;; accepted.  Numbers where the reading is not the plain number plus the
;;; counter are marked ★: those are the ones most worth checking.  The
;;; last column is for the reviewer: ✓, or the right reading.
;;;
;;; Generated from the rules each time, so nothing here is kept in SCM.

uses utf8;
false -> poplinewidth;                  ;;; one row, one line
lconstant HERE = sys_fname_path(popfilename);
pop11_compile(HERE <> '../count.p');

define join(l) -> s;
    lvars l, s = '', x;
    for x in l do
        if s = '' then x else s <> '、' <> x endif -> s
    endfor;
enddefine;

define row(written, rs, star);
    lvars written, rs, star;
    printf('| %p%p | %p | %p | |\n',
           [% written, if star then ' ★' else '' endif,
              hd(rs), join(tl(rs)) %]);
enddefine;

printf('# The counting table\n\n');
printf('From count.p.  ★: the reading is not the number plus the counter.\n');
printf('Last column: ✓ if right, or write the right reading.\n');

lvars c, n, lo, hi, plo, phi, nums;
for c in lp_count_counters() do
    lp_count_range(c) -> (lo, hi);
    lp_count_practice(c) -> (plo, phi);
    if phi - plo > 100 then
        ;;; A price range: the shapes, not every number in it.
        [% for n in [1 2 3 4 5 6 7 8 9 10 100 200 300 400 500 600 700 800
                     900 1000 2000 3000 4000 5000 6000 7000 8000 9000
                     10000 15000 14800 100000 1000000 10000000] do
               if n >= lo and n <= hi then n endif
           endfor %]
    else
        [% for n from plo to phi do n endfor,
           if hi >= 100 and phi < 100 then 100 endif,
           if hi >= 1000 and phi < 1000 then 1000 endif %]
    endif -> nums;
    printf('\n## %p (%p)\n\n', [% lp_count_written(c), c %]);
    printf('| written | reading | also accepted | check |\n|---|---|---|---|\n');
    for n in nums do
        row(lp_count_show(n, c), lp_count_readings(n, c), lp_count_tricky(n, c))
    endfor;
endfor;

printf('\n## Clock times\n\n| written | reading | also accepted | check |\n|---|---|---|---|\n');
lvars t;
for t in [{4 0} {7 0} {9 0} {9 30} {1 1} {3 3} {6 6} {8 8} {10 10} {12 45}] do
    row(t(1) sys_>< ':' sys_>< (if t(2) < 10 then '0' else '' endif) sys_>< t(2),
        lp_count_time(t(1), t(2), false), false)
endfor;
row('午前10時', lp_count_time(10, 0, "am"), false);
row('午後3時15分', lp_count_time(3, 15, "pm"), false);

printf('\n## Dates\n\n| written | reading | also accepted | check |\n|---|---|---|---|\n');
for t in [{1 1} {4 4} {4 20} {7 7} {9 9} {9 14} {12 24} {6 30}] do
    row(t(1) sys_>< '月' sys_>< t(2) sys_>< '日', lp_count_date(t(1), t(2)), false)
endfor;
