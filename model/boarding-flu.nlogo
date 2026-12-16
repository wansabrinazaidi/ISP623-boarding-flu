;; =====================================================================
;; Agent-Based Simulation of Seasonal Influenza Transmission and Adaptive
;; Protective Behaviour in Malaysian Boarding Schools Using NetLogo
;; ISP623 Autonomous Agents - Group Project
;;
;; This file holds the declarations, setup and the go loop. Each mechanism
;; lives in its own module (report Figure 5.1):
;;   setup.nls     constants, school layout, agents, friendship network
;;   schedule.nls  clock, timetable, movement
;;   disease.nls   contacts, transmission, SEIR progression
;;   behaviour.nls sensing, gossip, protection and reporting decisions
;;   policy.nls    governance strategies G0-G5 and the circuit-breaker
;;   metrics.nls   reporters for plots, monitors and BehaviorSpace
;;   tests.nls     verification tests (report Table 5.3)
;; 1 tick = 1 hour.
;; =====================================================================

__includes [ "setup.nls" "schedule.nls" "disease.nls" "behaviour.nls" "policy.nls" "metrics.nls" "tests.nls" ]

breed [ students student ]
breed [ prefects prefect ]
breed [ teachers teacher ]

globals [
  ;; clock (schedule.nls)
  hour day day-of-week weekend? sleeping-hour?
  weekday-plan weekend-plan
  ;; space (setup.nls)
  room-patches            ; list: room id -> patch-set where agents in that room stand
  room-lists              ; list: room id -> agents in that room this tick
  pupils                  ; agentset of students and prefects
  ;; fixed parameters (setup-constants in setup.nls)
  latent-min latent-max infectious-min infectious-max presymptomatic-ticks
  prob-symptomatic asymptomatic-infectiousness
  worry-update-rate w-salience w-gossip w-event
  w-risk w-fatigue protection-cost steepness fatigue-rate fatigue-decay
  base-report-prob rest-days screening-detection prefect-boost
  teacher-protect-prob teacher-report-prob
  ;; policy state (policy.nls)
  isolation-policy? mandate-active? cohorting-active? screening-active?
  breaker-on? breaker-days-left breaker-activations manual-mandate?
  ;; metrics (metrics.nls)
  initial-susceptible peak-infectious peak-day last-active-tick
  absent-student-days concealment-days
  inf-dorm inf-class inf-dining inf-surau inf-field
  daily-S daily-E daily-I daily-Q daily-R daily-prevalence daily-protection
  ;; testing hook (tests.nls)
  force-protection?
]

patches-own [ zone room-id ]

turtles-own [
  ;; identity and places
  form gender my-dorm my-class room timetable
  ;; disease
  state disease-timer symptom-timer iso-timer resting? rest-timer reported? concealing?
  ever-infected? newly-exposed? infector secondary-cases index-case?
  ;; behaviour
  worry anxiety conformity academic-pressure fatigue protective? prefect-nearby?
  awake-hours sick-seen-hours friend-reported? next-worry next-norm
]

to setup
  clear-all
  set force-protection? false
  setup-constants
  setup-world
  setup-agents
  setup-network
  setup-policy
  setup-disease
  setup-metrics
  reset-ticks                           ; must come before anything that reads ticks
  update-clock
  move-to-scheduled-location
  recolor-agents
end

to go
  if finished? [ stop ]
  update-clock                          ; schedule.nls
  move-to-scheduled-location            ; schedule.nls
  sense-environment                     ; behaviour.nls
  transmit                              ; disease.nls
  progress-disease                      ; disease.nls
  if hour = 6 [ decide-reporting ]      ; behaviour.nls (morning roll call)
  run-policy-controller                 ; policy.nls
  if hour = 22 [ gossip-and-decide ]    ; behaviour.nls (daily think step)
  update-metrics                        ; metrics.nls
  recolor-agents                        ; metrics.nls
  tick
end

to-report finished?
  report ticks >= max-days * 24 or not any? turtles with [ member? state [ "E" "Is" "Ia" "Q" ] ]
end
@#$#@#$#@
GRAPHICS-WINDOW
420
10
1076
446
-1
-1
8.0
1
11
1
1
1
0
0
0
1
0
80
0
52
1
1
1
ticks
30.0

BUTTON
10
10
95
45
setup
setup
NIL
1
T
OBSERVER
NIL
NIL
NIL
NIL
1

BUTTON
100
10
185
45
go
go
T
1
T
OBSERVER
NIL
NIL
NIL
NIL
0

BUTTON
190
10
300
45
go 1 day
repeat 24 [ go ]
NIL
1
T
OBSERVER
NIL
NIL
NIL
NIL
0

CHOOSER
10
50
405
95
policy
policy
"G0 Baseline" "G1 Isolation" "G2 Mask mandate" "G3 Cohorting" "G4 Screening" "G5 Circuit-breaker"
0

SLIDER
10
100
205
133
transmission-prob
transmission-prob
0.001
0.025
0.0097
0.0001
1
NIL
HORIZONTAL

SLIDER
210
100
405
133
protection-efficacy
protection-efficacy
0
1
0.3
0.05
1
NIL
HORIZONTAL

SLIDER
10
138
205
171
peer-influence
peer-influence
0
1
0.5
0.1
1
NIL
HORIZONTAL

SLIDER
210
138
405
171
compliance
compliance
0
1
0.75
0.05
1
NIL
HORIZONTAL

SLIDER
10
176
205
209
isolation-days
isolation-days
1
14
5
1
1
days
HORIZONTAL

SLIDER
210
176
405
209
exam-pressure
exam-pressure
0
1
0.5
0.1
1
NIL
HORIZONTAL

SLIDER
10
214
205
247
cb-threshold
cb-threshold
0.5
10
2
0.5
1
%
HORIZONTAL

SLIDER
210
214
405
247
cb-duration
cb-duration
1
21
7
1
1
days
HORIZONTAL

SLIDER
10
252
205
285
initial-immune
initial-immune
0
0.5
0.1
0.05
1
NIL
HORIZONTAL

SLIDER
210
252
405
285
index-cases
index-cases
0
10
2
1
1
NIL
HORIZONTAL

SLIDER
10
290
205
323
max-days
max-days
10
120
60
5
1
days
HORIZONTAL

SWITCH
210
290
405
323
adaptive-behaviour?
adaptive-behaviour?
0
1
-1000

BUTTON
10
330
135
365
introduce case
introduce-case
NIL
1
T
OBSERVER
NIL
NIL
NIL
NIL
1

BUTTON
140
330
270
365
mandate now
activate-mandate-now
NIL
1
T
OBSERVER
NIL
NIL
NIL
NIL
1

BUTTON
275
330
405
365
run tests
run-verification-tests
NIL
1
T
OBSERVER
NIL
NIL
NIL
NIL
1

CHOOSER
10
370
205
415
color-by
color-by
"disease state" "protection" "worry"
0

SWITCH
210
376
405
409
show-friendships?
show-friendships?
1
1
-1000

MONITOR
10
420
80
465
Day
day
0
1
11

MONITOR
85
420
205
465
Time
clock-string
0
1
11

MONITOR
210
420
305
465
% protective
pct-protective
1
1
11

MONITOR
310
420
405
465
Attack rate %
attack-rate
1
1
11

MONITOR
10
470
70
515
S
count turtles with [ state = "S" ]
0
1
11

MONITOR
75
470
135
515
E
count turtles with [ state = "E" ]
0
1
11

MONITOR
140
470
200
515
Is
count turtles with [ state = "Is" ]
0
1
11

MONITOR
205
470
265
515
Ia
count turtles with [ state = "Ia" ]
0
1
11

MONITOR
270
470
330
515
Q
count turtles with [ state = "Q" ]
0
1
11

MONITOR
335
470
405
515
R
count turtles with [ state = "R" ]
0
1
11

MONITOR
10
520
135
565
Sick bay load %
sickbay-load
1
1
11

MONITOR
140
520
270
565
Concealing
count pupils with [ concealing? ]
0
1
11

MONITOR
275
520
405
565
Breaker (activations)
(word ifelse-value breaker-on? [ "ON" ] [ "off" ] " (" breaker-activations ")")
0
1
11

TEXTBOX
10
572
405
640
Colours: grey S, yellow E, red Is (symptomatic), orange Ia (asymptomatic), violet Q (isolated), blue R. Circles = students, squares = prefects, people = teachers. Sliders can be changed while the model runs.
11
0.0
1

PLOT
420
452
745
662
Epidemic curve
days
% of agents
0.0
60.0
0.0
100.0
true
true
"" ""
PENS
"S" 1.0 0 -7500403 true "" "plotxy ticks / 24 pct-S"
"E" 1.0 0 -6459832 true "" "plotxy ticks / 24 pct-E"
"I" 1.0 0 -2674135 true "" "plotxy ticks / 24 pct-I"
"Q" 1.0 0 -8630108 true "" "plotxy ticks / 24 pct-Q"
"R" 1.0 0 -13345367 true "" "plotxy ticks / 24 pct-R"

PLOT
750
452
1076
662
Protection vs prevalence
days
%
0.0
60.0
0.0
50.0
true
true
"" ""
PENS
"% protective" 1.0 0 -13345367 true "" "plotxy ticks / 24 pct-protective"
"% infectious" 1.0 0 -2674135 true "" "plotxy ticks / 24 pct-infectious"

PLOT
420
667
745
862
Infections by location
0 dorm 1 class 2 dining 3 surau 4 field
infections
0.0
5.0
0.0
50.0
true
true
"" ""
PENS
"infections" 1.0 1 -955883 true "" "plot-pen-reset plotxy 0 inf-dorm plotxy 1 inf-class plotxy 2 inf-dining plotxy 3 inf-surau plotxy 4 inf-field"

PLOT
750
667
1076
862
Sick bay load
days
% of pupils
0.0
60.0
0.0
5.0
true
true
"" ""
PENS
"in sick bay" 1.0 0 -8630108 true "" "plotxy ticks / 24 sickbay-load"
"breaker threshold" 1.0 0 -7500403 true "" "plotxy ticks / 24 cb-threshold"
@#$#@#$#@
## WHAT IS IT?

An agent-based model of seasonal influenza in a Malaysian fully residential (boarding) school. 400 pupils (370 students and 30 prefects) and 20 day-teachers follow an hourly timetable through 20 dorm rooms, 20 classrooms, a dining hall, a surau, a field and a sick bay. Influenza spreads through contacts inside rooms (SEIR with symptomatic and asymptomatic infection). Pupils sense visible symptoms around them, share worry with friends, decide every evening whether to wear a mask and practise hygiene, and decide every morning whether to report symptoms or hide them. Six school policies (G0-G5) can be compared.

## HOW IT WORKS

One tick is one hour. Each tick: update clock -> move to timetabled room -> sense symptomatic room-mates -> transmission (synchronous) -> disease progression -> (06:00) report or conceal -> policy controller -> (22:00) gossip and protective decision -> metrics.

Infection probability per contact: beta x m_L x iota_j x (1 - eps P_i)(1 - eps P_j). Protection choice: logistic of U = w_R k W + w_N c N - w_F F - kappa. Reporting probability: q0 x max(0, 1 - a X D / 7). Full equations are in the project report, Section 3.

Policies: G0 baseline (sick pupils rest in the dorm), G1 sick-bay isolation, G2 mask mandate (enforced more strongly near prefects), G3 form cohorting at meals and prayers, G4 daily symptom screening, G5 adaptive circuit-breaker (G2 + G3 switch on for cb-duration days when sick-bay load reaches cb-threshold %). The compliance slider applies to the mandate and to cohorting.

## HOW TO USE IT

Press setup, then go. Change sliders or the policy chooser while it runs. "introduce case" infects a random pupil, "mandate now" switches on a mask mandate immediately, "run tests" runs the verification tests and prints the results in the Command Center. BehaviorSpace contains experiments E1-E4 (report Table 6.2), S1 (behaviour on/off) and T7 (R0 calibration).

## THINGS TO NOTICE

Watch the protection plot rise after prevalence rises, then fall as fatigue builds. Compare G1 with long isolation-days and high exam-pressure: more pupils conceal symptoms.

## CREDITS AND REFERENCES

ISP623 Autonomous Agents group project, Universiti Teknologi MARA. See the report for references.
@#$#@#$#@
default
true
0
Polygon -7500403 true true 150 5 40 250 150 205 260 250

circle
false
0
Circle -7500403 true true 0 0 300

person
false
0
Circle -7500403 true true 110 5 80
Polygon -7500403 true true 105 90 120 195 90 285 105 300 135 300 150 225 165 300 195 300 210 285 180 195 195 90
Rectangle -7500403 true true 127 79 172 94
Polygon -7500403 true true 195 90 240 150 225 180 165 105
Polygon -7500403 true true 105 90 60 150 75 180 135 105

square
false
0
Rectangle -7500403 true true 30 30 270 270
@#$#@#$#@
NetLogo 6.4.0
@#$#@#$#@
@#$#@#$#@
@#$#@#$#@
<experiments>
  <experiment name="E1-peer-influence-x-transmission" repetitions="50" runMetricsEveryStep="false">
    <setup>random-seed behaviorspace-run-number
setup</setup>
    <go>go</go>
    <timeLimit steps="1440"/>
    <metric>attack-rate</metric>
    <metric>peak-prevalence</metric>
    <metric>day-of-peak</metric>
    <metric>epidemic-duration</metric>
    <metric>major-outbreak?</metric>
    <metric>number-of-waves</metric>
    <metric>learning-loss</metric>
    <metric>mean-protection</metric>
    <metric>concealment-days</metric>
    <metric>share-dorm</metric>
    <metric>share-class</metric>
    <metric>share-dining</metric>
    <metric>share-surau</metric>
    <metric>share-field</metric>
    <metric>breaker-activations</metric>
    <metric>index-secondary-cases</metric>
    <metric>daily-prevalence</metric>
    <metric>daily-protection</metric>
    <metric>daily-S</metric>
    <metric>daily-E</metric>
    <metric>daily-I</metric>
    <metric>daily-Q</metric>
    <metric>daily-R</metric>
    <enumeratedValueSet variable="transmission-prob">
      <value value="0.006"/>
      <value value="0.0097"/>
      <value value="0.0135"/>
      <value value="0.0172"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="protection-efficacy">
      <value value="0.3"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="peer-influence">
      <value value="0"/>
      <value value="0.2"/>
      <value value="0.4"/>
      <value value="0.6"/>
      <value value="0.8"/>
      <value value="1.0"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="compliance">
      <value value="0.75"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="isolation-days">
      <value value="5"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="exam-pressure">
      <value value="0.5"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="cb-threshold">
      <value value="2"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="cb-duration">
      <value value="7"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="initial-immune">
      <value value="0.1"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="index-cases">
      <value value="2"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="max-days">
      <value value="60"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="policy">
      <value value="&quot;G0 Baseline&quot;"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="adaptive-behaviour?">
      <value value="true"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="color-by">
      <value value="&quot;disease state&quot;"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="show-friendships?">
      <value value="false"/>
    </enumeratedValueSet>
  </experiment>
  <experiment name="E2-policy-x-compliance" repetitions="50" runMetricsEveryStep="false">
    <setup>random-seed behaviorspace-run-number
setup</setup>
    <go>go</go>
    <timeLimit steps="1440"/>
    <metric>attack-rate</metric>
    <metric>peak-prevalence</metric>
    <metric>day-of-peak</metric>
    <metric>epidemic-duration</metric>
    <metric>major-outbreak?</metric>
    <metric>number-of-waves</metric>
    <metric>learning-loss</metric>
    <metric>mean-protection</metric>
    <metric>concealment-days</metric>
    <metric>share-dorm</metric>
    <metric>share-class</metric>
    <metric>share-dining</metric>
    <metric>share-surau</metric>
    <metric>share-field</metric>
    <metric>breaker-activations</metric>
    <metric>index-secondary-cases</metric>
    <metric>daily-prevalence</metric>
    <metric>daily-protection</metric>
    <metric>daily-S</metric>
    <metric>daily-E</metric>
    <metric>daily-I</metric>
    <metric>daily-Q</metric>
    <metric>daily-R</metric>
    <enumeratedValueSet variable="transmission-prob">
      <value value="0.0097"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="protection-efficacy">
      <value value="0.3"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="peer-influence">
      <value value="0.5"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="compliance">
      <value value="0.25"/>
      <value value="0.5"/>
      <value value="0.75"/>
      <value value="1.0"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="isolation-days">
      <value value="5"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="exam-pressure">
      <value value="0.5"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="cb-threshold">
      <value value="2"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="cb-duration">
      <value value="7"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="initial-immune">
      <value value="0.1"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="index-cases">
      <value value="2"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="max-days">
      <value value="60"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="policy">
      <value value="&quot;G0 Baseline&quot;"/>
      <value value="&quot;G1 Isolation&quot;"/>
      <value value="&quot;G2 Mask mandate&quot;"/>
      <value value="&quot;G3 Cohorting&quot;"/>
      <value value="&quot;G4 Screening&quot;"/>
      <value value="&quot;G5 Circuit-breaker&quot;"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="adaptive-behaviour?">
      <value value="true"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="color-by">
      <value value="&quot;disease state&quot;"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="show-friendships?">
      <value value="false"/>
    </enumeratedValueSet>
  </experiment>
  <experiment name="E3-isolation-x-exam-pressure" repetitions="50" runMetricsEveryStep="false">
    <setup>random-seed behaviorspace-run-number
setup</setup>
    <go>go</go>
    <timeLimit steps="1440"/>
    <metric>attack-rate</metric>
    <metric>peak-prevalence</metric>
    <metric>day-of-peak</metric>
    <metric>epidemic-duration</metric>
    <metric>major-outbreak?</metric>
    <metric>number-of-waves</metric>
    <metric>learning-loss</metric>
    <metric>mean-protection</metric>
    <metric>concealment-days</metric>
    <metric>share-dorm</metric>
    <metric>share-class</metric>
    <metric>share-dining</metric>
    <metric>share-surau</metric>
    <metric>share-field</metric>
    <metric>breaker-activations</metric>
    <metric>index-secondary-cases</metric>
    <metric>daily-prevalence</metric>
    <metric>daily-protection</metric>
    <metric>daily-S</metric>
    <metric>daily-E</metric>
    <metric>daily-I</metric>
    <metric>daily-Q</metric>
    <metric>daily-R</metric>
    <enumeratedValueSet variable="transmission-prob">
      <value value="0.0097"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="protection-efficacy">
      <value value="0.3"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="peer-influence">
      <value value="0.5"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="compliance">
      <value value="0.75"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="isolation-days">
      <value value="3"/>
      <value value="5"/>
      <value value="7"/>
      <value value="10"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="exam-pressure">
      <value value="0"/>
      <value value="0.5"/>
      <value value="1.0"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="cb-threshold">
      <value value="2"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="cb-duration">
      <value value="7"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="initial-immune">
      <value value="0.1"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="index-cases">
      <value value="2"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="max-days">
      <value value="60"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="policy">
      <value value="&quot;G1 Isolation&quot;"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="adaptive-behaviour?">
      <value value="true"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="color-by">
      <value value="&quot;disease state&quot;"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="show-friendships?">
      <value value="false"/>
    </enumeratedValueSet>
  </experiment>
  <experiment name="E4-circuit-breaker" repetitions="50" runMetricsEveryStep="false">
    <setup>random-seed behaviorspace-run-number
setup</setup>
    <go>go</go>
    <timeLimit steps="1440"/>
    <metric>attack-rate</metric>
    <metric>peak-prevalence</metric>
    <metric>day-of-peak</metric>
    <metric>epidemic-duration</metric>
    <metric>major-outbreak?</metric>
    <metric>number-of-waves</metric>
    <metric>learning-loss</metric>
    <metric>mean-protection</metric>
    <metric>concealment-days</metric>
    <metric>share-dorm</metric>
    <metric>share-class</metric>
    <metric>share-dining</metric>
    <metric>share-surau</metric>
    <metric>share-field</metric>
    <metric>breaker-activations</metric>
    <metric>index-secondary-cases</metric>
    <metric>daily-prevalence</metric>
    <metric>daily-protection</metric>
    <metric>daily-S</metric>
    <metric>daily-E</metric>
    <metric>daily-I</metric>
    <metric>daily-Q</metric>
    <metric>daily-R</metric>
    <enumeratedValueSet variable="transmission-prob">
      <value value="0.0097"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="protection-efficacy">
      <value value="0.3"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="peer-influence">
      <value value="0.5"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="compliance">
      <value value="0.75"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="isolation-days">
      <value value="5"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="exam-pressure">
      <value value="0.5"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="cb-threshold">
      <value value="0.5"/>
      <value value="1"/>
      <value value="2"/>
      <value value="5"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="cb-duration">
      <value value="3"/>
      <value value="7"/>
      <value value="14"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="initial-immune">
      <value value="0.1"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="index-cases">
      <value value="2"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="max-days">
      <value value="60"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="policy">
      <value value="&quot;G5 Circuit-breaker&quot;"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="adaptive-behaviour?">
      <value value="true"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="color-by">
      <value value="&quot;disease state&quot;"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="show-friendships?">
      <value value="false"/>
    </enumeratedValueSet>
  </experiment>
  <experiment name="S1-behaviour-on-off" repetitions="50" runMetricsEveryStep="false">
    <setup>random-seed behaviorspace-run-number
setup</setup>
    <go>go</go>
    <timeLimit steps="1440"/>
    <metric>attack-rate</metric>
    <metric>peak-prevalence</metric>
    <metric>day-of-peak</metric>
    <metric>epidemic-duration</metric>
    <metric>major-outbreak?</metric>
    <metric>number-of-waves</metric>
    <metric>learning-loss</metric>
    <metric>mean-protection</metric>
    <metric>concealment-days</metric>
    <metric>share-dorm</metric>
    <metric>share-class</metric>
    <metric>share-dining</metric>
    <metric>share-surau</metric>
    <metric>share-field</metric>
    <metric>breaker-activations</metric>
    <metric>index-secondary-cases</metric>
    <metric>daily-prevalence</metric>
    <metric>daily-protection</metric>
    <metric>daily-S</metric>
    <metric>daily-E</metric>
    <metric>daily-I</metric>
    <metric>daily-Q</metric>
    <metric>daily-R</metric>
    <enumeratedValueSet variable="transmission-prob">
      <value value="0.0097"/>
      <value value="0.0135"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="protection-efficacy">
      <value value="0.3"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="peer-influence">
      <value value="0.5"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="compliance">
      <value value="0.75"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="isolation-days">
      <value value="5"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="exam-pressure">
      <value value="0.5"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="cb-threshold">
      <value value="2"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="cb-duration">
      <value value="7"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="initial-immune">
      <value value="0.1"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="index-cases">
      <value value="2"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="max-days">
      <value value="60"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="policy">
      <value value="&quot;G0 Baseline&quot;"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="adaptive-behaviour?">
      <value value="true"/>
      <value value="false"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="color-by">
      <value value="&quot;disease state&quot;"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="show-friendships?">
      <value value="false"/>
    </enumeratedValueSet>
  </experiment>
  <experiment name="T7-R0-calibration" repetitions="200" runMetricsEveryStep="false">
    <setup>random-seed behaviorspace-run-number
setup</setup>
    <go>go</go>
    <timeLimit steps="240"/>
    <metric>index-secondary-cases</metric>
    <metric>attack-rate</metric>
    <enumeratedValueSet variable="transmission-prob">
      <value value="0.0097"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="protection-efficacy">
      <value value="0.3"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="peer-influence">
      <value value="0.5"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="compliance">
      <value value="0.75"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="isolation-days">
      <value value="5"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="exam-pressure">
      <value value="0.5"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="cb-threshold">
      <value value="2"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="cb-duration">
      <value value="7"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="initial-immune">
      <value value="0"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="index-cases">
      <value value="1"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="max-days">
      <value value="10"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="policy">
      <value value="&quot;G0 Baseline&quot;"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="adaptive-behaviour?">
      <value value="false"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="color-by">
      <value value="&quot;disease state&quot;"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="show-friendships?">
      <value value="false"/>
    </enumeratedValueSet>
  </experiment>
</experiments>
@#$#@#$#@
@#$#@#$#@
default
0.0
-0.2 0 0.0 1.0
0.0 1 1.0 0.0
0.2 0 0.0 1.0
link direction
true
0
Line -7500403 true 150 150 90 180
Line -7500403 true 150 150 210 180
@#$#@#$#@
0
@#$#@#$#@
