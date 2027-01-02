import BihLaw.Defeasible

/-!
# BIH-4256: a close relative's name and savings on the web page (Kanton Sarajevo law on officials' property čl. 20 st. 4 with 8 st. 2 and 17 st. 1 tač. b) vs data limited to what the purpose needs (state Zakon o zaštiti ličnih podataka čl. 7 st. 1 tač. c)

Formalized in MH-3688. Same pattern as BIH-4040 (Tuzla Canton) and BIH-4264 (Posavina Canton), with one difference on the clause below.

* Cantonal law (18/19, 12/22) čl. 20 st. 4: 'Podaci iz člana 8. i 17. ovog zakona će biti dostupni i objavljeni na web stranici.' Čl. 8 st. 2: where the relatives' property is separate, a declaration is made 'posebno za svakog člana sa
  registrovanom imovinom na njegovo ime'; st. 1 tač. e: deposits and savings. Čl. 17 st. 1 tač. b: 'ime i prezime bliskih srodnika koji podnose prijavu'; only the personal number 'se ne objavljuje javno' (tač. c). Čl. 4 tač. d: a child, a parent too.
* Data law (12/25) čl. 7 st. 1 tač. c: 'podaci moraju biti primjereni, relevantni i ograničeni na ono što je neophodno u odnosu na svrhe za koje se obrađuju'. Čl. 120: applied after 210 days from its entry into force.
* The purpose: cantonal law čl. 3: the principles of čl. 2, 'transparentnosti, zaštite integriteta javne funkcije, sprječavanje koruptivnog djelovanja …, te sprječavanje nezakonitog bogaćenja'.
* Data law čl. 25 st. 1: a special law may restrict čl. 7 where the restriction 'predstavlja neophodnu i proporcionalnu mjeru u demokratskom društvu'. Čl. 116 st. 2: time until 8. 3. 2027 for processing already begun.

Necessity (čl. 7) and the quality of the restriction (čl. 25) are open terms: the conflict holds **if** both are denied for this relative.

**No clause on every processing.** The laws of Tuzla and Posavina have 'svaka obrada' of data from the register done in accordance with the data protection law. Kanton Sarajevo had the same words in čl. 17 st. 3 of 18/19; 12/22 čl. 6 deleted them. What is left
is čl. 19 st. 2: the Office may 'pribavljati i obrađivati lične podatke u skladu sa Zakonom o zaštiti ličnih podataka Bosne i Hercegovine, isključivo u svrhu provjere tačnosti, odnosno istinitosti navoda sadržanih u prijavi imovine'. By its words it is about
checking declarations, not about publishing them under čl. 20. An inference: `settled_if_checking_clause_orders` is the other reading.
-/

namespace BihLaw.Findings.Bih4256

/-- A close relative's declared property before the Office. -/
structure Entry where
  /-- day of the publication, `YYYYMMDD` -/
  day : Nat
  /-- a declaration was made for this relative (čl. 8 st. 2) -/
  declared : Bool
  /-- this processing had begun before the data law applied (čl. 116 st. 2) -/
  begunBefore : Bool
  deriving Repr

/-- What the Office puts on the web page. -/
inductive Page where
  /-- all data of čl. 8 and 17 but the personal number: also the relative's name beside his or her savings -/
  | everything
  /-- the official's data, without the relative's name and savings -/
  | officialOnly
  /-- only where the property is (čl. 20 st. 3) -/
  | placesOnly
  | nothing
  deriving Repr, DecidableEq

def cantonalLaw : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law,
    act := "Zakon o prijavljivanju i postupku provjere podataka o imovini nosioca javnih funkcija u Kantonu Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 18/19, 12/22", article := "čl. 20 st. 4" }

def dataLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o zaštiti ličnih podataka", gazette := "Službeni glasnik BiH 12/25", article }

/-- Data law čl. 7 st. 1 tač. c: naming the relative with his or her savings on the web is necessary for the purposes of čl. 3 of the cantonal law. -/
def necessary : OpenTerm Entry :=
  { term := "ograničeni na ono što je neophodno u odnosu na svrhe za koje se obrađuju"
    source := dataLaw "čl. 7 st. 1 tač. c"
    decidedBy := "the Office as controller, on supervision the Agency for personal data protection, under court review"
    why := "the law gives no measure of necessity; the Office can check the data without publishing them, but the cantonal law also names transparency as a purpose" }

/-- Data law čl. 25 st. 1: the cantonal law restricts čl. 7 in the way that article admits. -/
def admissibleRestriction : OpenTerm Entry :=
  { term := "neophodnu i proporcionalnu mjeru u demokratskom društvu"
    source := dataLaw "čl. 25 st. 1"
    decidedBy := "the Agency for personal data protection and the courts"
    why := "a judgment on necessity and proportionality; the law only lists the aims" }

/-- Cantonal law čl. 20 st. 4 with 8 and 17 (quoted above). Conditions: a declaration was made for the relative; the law is in force since 11. 5. 2019 (čl. 29). Compliant: all data are published. -/
def publishAll : Norm Entry Page :=
  { source := cantonalLaw
    enacted := 20190511
    scope := fun s => 20190511 ≤ s.day ∧ s.declared = true
    deontic := .duty fun _ c => c = .everything }

/-- Data law čl. 7 st. 1 tač. c (quoted above). Exceptions: the publication is necessary; the cantonal law is an admissible restriction (čl. 25 st. 1); time to align older processing (čl. 116 st. 2). Compliant: the relative's data stay off the page. -/
def onlyNecessary : Norm Entry Page :=
  { source := dataLaw "čl. 7 st. 1 tač. c"
    enacted := 20250308
    scope := fun s => 20251005 ≤ s.day ∧ s.declared = true
    exceptions :=
      [{ source := dataLaw "čl. 7 st. 1 tač. c", holds := necessary.Holds },
       { source := dataLaw "čl. 25 st. 1", holds := admissibleRestriction.Holds },
       { source := dataLaw "čl. 116 st. 2", holds := fun s => s.begunBefore = true ∧ s.day < 20270308 }]
    deontic := .duty fun _ c => c ≠ .everything }

theorem unsettled : ¬ Settled publishAll onlyNecessary ∧ ¬ Settled onlyNecessary publishAll :=
  unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)

/-- Every relative with a declaration is a case, if both terms are denied and the time of čl. 116 st. 2 does not help: the processing began after October 2025, or the publication is of 8. 3. 2027 or later. -/
theorem conflict_at (s : Entry) (hday : 20251005 ≤ s.day) (hdec : s.declared = true) (hnew : ¬ (s.begunBefore = true ∧ s.day < 20270308))
    (hn : ¬ necessary.Holds s) (hr : ¬ admissibleRestriction.Holds s) : GenuineConflictAt publishAll onlyNecessary s := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl ⟨Nat.le_trans (by decide) hday, hdec⟩, ⟨⟨hday, hdec⟩, ?_⟩, fun c hc => hc.2 hc.1⟩, unsettled⟩
  intro e he
  simp only [onlyNecessary, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl
  · exact hn
  · exact hr
  · exact hnew

def witness : Entry := { day := 20270415, declared := true, begunBefore := false }

/-- The witness in words: a member of the cantonal assembly takes office in February 2027 and declares, separately, the savings of a mother who lives on her own. In April 2027 the Office publishes the declarations. The cantonal law wants the mother's
name and her savings on the web page; the state law keeps them off it, if naming her there is found unnecessary for the purpose and the cantonal law no admissible restriction. -/
theorem conflict (hn : ¬ necessary.Holds witness) (hr : ¬ admissibleRestriction.Holds witness) : GenuineConflict publishAll onlyNecessary :=
  ⟨witness, conflict_at witness (by decide) rfl (by decide) hn hr⟩

/-! ## Controls -/

/-- If the publication is necessary, nothing collides. -/
theorem no_collision_if_necessary (s : Entry) (h : necessary.Holds s) : ¬ Collide publishAll onlyNecessary s :=
  fun hc => hc.2.1.2 _ (List.mem_cons_self ..) h

/-- Nor if the cantonal law is a restriction čl. 25 st. 1 admits. -/
theorem no_collision_if_restriction (s : Entry) (h : admissibleRestriction.Holds s) : ¬ Collide publishAll onlyNecessary s :=
  fun hc => hc.2.1.2 _ (List.mem_cons_of_mem _ (List.mem_cons_self ..)) h

/-- Nor while the time of čl. 116 st. 2 runs for processing begun before October 2025. -/
theorem no_collision_in_transition (s : Entry) (h : s.begunBefore = true ∧ s.day < 20270308) : ¬ Collide publishAll onlyNecessary s :=
  fun hc => hc.2.1.2 _ (List.mem_cons_of_mem _ (List.mem_cons_of_mem _ (List.mem_cons_self ..))) h

/-- The other reading of čl. 19 st. 2: čl. 20 st. 4 gives way to the state data law. -/
def publishUnderDataLaw : Norm Entry Page := { publishAll with yields := fun src => src.act = "Zakon o zaštiti ličnih podataka" }

/-- Then the pair is settled for the state law. -/
theorem settled_if_checking_clause_orders : Settled onlyNecessary publishUnderDataLaw := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact Jurisdiction.noConfusion h.1
  | posterior => exact Jurisdiction.noConfusion h.1
  | superior =>
    rcases h.1 with ⟨h, _⟩ | ⟨h, _⟩ | h
    · exact Jurisdiction.noConfusion h
    · exact Jurisdiction.noConfusion h
    · exact h
  | express =>
    rcases h with h | h
    · exact h
    · exact h.1

/-- The reading on which čl. 20 st. 3 limits st. 4: only where the property is has to be published. Then nothing collides. -/
def publishPlaces : Norm Entry Page := { publishAll with deontic := .duty fun _ c => c ≠ .nothing }

theorem no_collision_if_places_only (s : Entry) : ¬ Collide publishPlaces onlyNecessary s :=
  fun h => h.2.2 .placesOnly ⟨(by decide : Page.placesOnly ≠ .nothing), (by decide : Page.placesOnly ≠ .everything)⟩

end BihLaw.Findings.Bih4256
