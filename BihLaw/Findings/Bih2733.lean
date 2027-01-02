import BihLaw.Defeasible

/-!
# BIH-2733: time for giving environmental information: 15 days, up to a month when it is complex (čl. 38 st. 3), or 15 days (čl. 41 st. 1)

FBiH Zakon o zaštiti okoliša (15/21).

* Čl. 38 st. 1 binds 'Federalno ministarstvo, kantonalna ministarstva i drugi organi uprave i pravna lica koja vrše javna ovlaštenja, a posjeduju informaciju o okolišu'.
  St. 3: 'Informacije o okolišu iz stava (1) ovoga člana se stavljaju na raspolaganje što je prije moguće, a najkasnije u roku od 15 dana od dana podnošenja
  zahtjeva osim u slučajevima kada sadržaj i složenost datih informacija opravdava produženje ovoga roka do jednog mjeseca.' St. 4: the applicant is told of every extension.
* Čl. 41 st. 1: 'Federalno i kantonalno ministarstvo na zahtjev javnosti, u roku od 15 dana, dostavlja informacije o okolišu ili ih čini javno dostupnim putem internet
  stranice ministarstva o čemu podnosioca zahtjeva obavještava u pisanom obliku.' St. 2: 'Uvid se odnosi na: …' (the description of a proposed activity, the study).

**The rules compared.** The extension of čl. 38 st. 3 is a rule for the complex cases of every body; čl. 41 st. 1 is a rule for every request to a
ministry. They cross. If čl. 38 st. 3 is compared whole, with the 15 days, čl. 41 is the narrower rule and a ministry has no extension (`settled_if_whole`). If čl. 41
only repeats the basic time, the extension reaches it as an exception and nothing collides (`no_collision_if_repeated`); for this speaks that čl. 38 st. 1 names
the ministries first, against it that čl. 41 st. 1 neither refers to čl. 38 nor says 'osim'. If čl. 41 is only about the file of a proposed activity (st. 2), a request
for anything else meets čl. 38 alone (`apart_if_file_only`), and the overlap is a complex request for such a file. No words decide.

**Open term**: whether 'sadržaj i složenost … opravdava produženje' is for the body that holds the information, under the remedies of čl. 42. The theorem takes three
determinations: that the witness request is complex, that it would be so before another body too, and that a request for one report is not.
-/

namespace BihLaw.Findings.Bih2733

/-- A request for environmental information that the body holds and has no ground to refuse (čl. 39). -/
structure Request where
  /-- It is made to the federal or a cantonal ministry (otherwise to another body of čl. 38 st. 1). -/
  toMinistry : Bool
  /-- It is for the file of a proposed activity (čl. 41 st. 2). -/
  activityFile : Bool
  /-- How many reports are asked for. -/
  reports : Nat
  /-- The length of the month that runs from the request, in days. -/
  monthDays : Nat
  deriving Repr

/-- When the information is given, in days from the request, and whether the applicant was told of an extension (čl. 38 st. 4). -/
structure Answer where
  day : Nat
  toldOfExtension : Bool
  deriving Repr

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zaštiti okoliša", gazette := "Službene novine Federacije BiH 15/21", article }

/-- 'Sadržaj i složenost datih informacija opravdava produženje ovoga roka' (čl. 38 st. 3). -/
def complexity : OpenTerm Request :=
  { term := "sadržaj i složenost datih informacija opravdava produženje ovoga roka", source := src "čl. 38 st. 3"
    decidedBy := "the body that holds the information; on a remedy, the second-instance body or the court (čl. 42 st. 2)"
    why := "the law gives no measure of content or complexity" }

/-- Čl. 38 st. 3, second half, with st. 4: in a complex case, any body of st. 1 may give the information within one month if it tells the applicant. -/
def extension : Norm Request Answer :=
  { source := src "čl. 38 st. 3, 4", scope := fun r => complexity.Holds r
    deontic := .permission fun r a => a.toldOfExtension = true ∧ a.day ≤ r.monthDays }

/-- Čl. 41 st. 1: a ministry gives the information within 15 days. -/
def fifteenDays : Norm Request Answer :=
  { source := src "čl. 41 st. 1", scope := fun r => r.toMinistry = true, deontic := .duty fun _ a => a.day ≤ 15 }

/-- All emission reports of a steelworks for ten years, asked of the ministry. -/
def witness : Request := { toMinistry := true, activityFile := false, reports := 120, monthDays := 31 }

/-- The same request to another body, such as an institute with public powers. -/
def elsewhere : Request := { witness with toMinistry := false }

/-- A request to the ministry for one report. -/
def simple : Request := { witness with reports := 1 }

theorem collide (h : Determined [complexity] witness) : Collide extension fifteenDays witness :=
  ⟨Norm.applies_of_no_exceptions rfl (h _ (List.mem_cons_self ..)), Norm.applies_of_no_exceptions rfl rfl,
    ⟨25, true⟩, ⟨rfl, by decide⟩, fun k => absurd k (by decide)⟩

/-- The witness in words: a resident asks the ministry for ten years of emission reports; the ministry extends the time for their volume, tells the resident, and gives
them on the 25th day. Čl. 38 st. 3 allows it, čl. 41 st. 1 does not. The conditions cross: another body has the extension and no čl. 41, and a simple request to
the ministry falls under čl. 41 and has no extension. -/
theorem conflict (h : Determined [complexity] witness) (h' : Determined [complexity] elsewhere) (hs : ¬ complexity.Holds simple) :
    GenuineConflict extension fifteenDays :=
  ⟨witness, collide h, unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := elsewhere) (h' _ (List.mem_cons_self ..)) (fun k => Bool.noConfusion k))
    (not_moreSpecific_of (t := simple) rfl hs)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Controls: the readings not taken -/

/-- Čl. 38 st. 3 as one rule on the time, for every request to every body. -/
def wholeTime : Norm Request Answer :=
  { source := src "čl. 38 st. 3, 4", scope := fun _ => True
    deontic := .permission fun r a => a.day ≤ 15 ∨ (complexity.Holds r ∧ a.toldOfExtension = true ∧ a.day ≤ r.monthDays) }

/-- Then čl. 41 st. 1 is the narrower rule, for the ministries, and prevails. -/
theorem settled_if_whole : Settled fifteenDays wholeTime :=
  settled_specialis_within_act rfl rfl rfl ⟨fun _ _ => trivial, elsewhere, trivial, fun k => Bool.noConfusion k⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Čl. 41 st. 1 if it only repeated the basic time, so that the extension reached it. -/
def fifteenDaysRepeated : Norm Request Answer :=
  { fifteenDays with exceptions := [{ source := src "čl. 38 st. 3", holds := fun r => complexity.Holds r }] }

theorem no_collision_if_repeated (r : Request) : ¬ Collide extension fifteenDaysRepeated r :=
  fun h => h.2.1.2 _ (List.mem_cons_self ..) h.1.1

/-- Čl. 41 st. 1 if it spoke only of the file of a proposed activity (st. 2). -/
def fifteenDaysFile : Norm Request Answer :=
  { fifteenDays with scope := fun r => r.toMinistry = true ∧ r.activityFile = true }

theorem apart_if_file_only (r : Request) (h : r.activityFile = false) : ¬ Collide extension fifteenDaysFile r :=
  fun k => Bool.noConfusion (h.symm.trans k.2.1.1.2)

end BihLaw.Findings.Bih2733
