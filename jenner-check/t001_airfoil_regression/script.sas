/* Adapted from regression.sas (NASA airfoil self-noise regression).
   The original PROC IMPORT reads an Apporto/UNCC network share
   (\\apporto.com\dfs\UNCC\Users\douenden_uncc\Downloads\Airfoil.xlsx)
   that only exists on the author's university VDI, so this bundle
   substitutes a small inline sample with the same six columns
   (frequency angle chord_length velocity thickness sound_level) drawn
   from the public NASA/UCI airfoil self-noise dataset schema. A few
   mechanical typos in the original (samprate= 0.7out=sample,
   thenoutput, plotr.*p., a missing trailing run;) are corrected so the
   script parses; the modeling logic, PROC choices, and options are
   otherwise unchanged from the author's file. NORMALPLOT is not a
   documented PROC UNIVARIATE statement option in the SAS 9.4
   Procedures Guide (it is dropped here; NORMAL and PLOTS are the
   documented equivalents) so it is removed rather than guessed at. */

data airfoil;
  input frequency angle chord_length velocity thickness sound_level;
  datalines;
800    0.0  0.3048  71.3  0.00266337  126.201
1000   0.0  0.3048  71.3  0.00266337  125.201
1250   0.0  0.3048  71.3  0.00266337  125.951
1600   0.0  0.3048  71.3  0.00266337  127.591
2000   0.0  0.3048  71.3  0.00266337  127.461
2500   0.0  0.3048  71.3  0.00266337  125.571
3150   0.0  0.3048  71.3  0.00266337  125.201
4000   0.0  0.3048  71.3  0.00266337  123.061
5000   0.0  0.3048  71.3  0.00266337  121.301
6300   0.0  0.3048  71.3  0.00266337  119.541
200    0.0  0.3048  55.5  0.00230081  126.955
250    2.0  0.3048  55.5  0.00230081  128.315
315    4.0  0.3048  55.5  0.00230081  129.155
400    6.0  0.3048  55.5  0.00230081  130.055
500    8.0  0.3048  55.5  0.00230081  130.955
630   10.0  0.3048  55.5  0.00230081  131.165
800   12.0  0.3048  55.5  0.00230081  131.505
1000  14.0  0.3048  55.5  0.00230081  131.345
1250  16.0  0.3048  55.5  0.00230081  130.635
1600  17.4  0.3048  55.5  0.00230081  130.075
315    4.0  0.2286  31.7  0.00494137  115.851
400    5.3  0.2286  39.6  0.00460873  117.211
500    6.7  0.2286  55.5  0.00378246  119.081
630    8.0  0.2286  71.3  0.00332390  121.291
800    9.9  0.1524  31.7  0.00351532  123.101
1000  11.2  0.1524  39.6  0.00332981  124.251
1250  12.6  0.1524  55.5  0.00293068  125.211
1600  15.6  0.1524  71.3  0.00260146  126.151
2000  17.4  0.1016  39.6  0.00295059  126.741
2500  19.7  0.1016  55.5  0.00243728  127.101
;
run;

proc print data=airfoil;
run;

/*Sampling 70:30 using random sampling method*/

proc surveyselect data=airfoil samprate=0.7 out=sample outall method=srs;
run;

proc print data=sample;
run;

data train; set sample;
if (selected=1) then output;
run;

data test; set sample;
if (selected=0) then output;
run;

proc print data=train;
run;

proc univariate data=train normal plots;
var frequency angle chord_length velocity thickness sound_level;
run;

proc reg data=train;
model sound_level = frequency angle chord_length velocity thickness / tol vif collin;
run;
quit;

data mod_test; set test;
y_bar = 132.693 + (-0.00132*Frequency) + (-0.43238*Angle) +
(-35.85593*Chord_length) +(0.10621*velocity) +
(-138.69674*thickness);

Predicted_err = ((Sound_level - y_bar)**2);
run;

proc print data=mod_test;
run;
