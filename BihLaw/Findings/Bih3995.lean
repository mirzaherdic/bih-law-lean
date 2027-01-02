import BihLaw.Defeasible

/-!
# BIH-3995 (rejected): social aid for refugees and foreigners under subsidiary protection in Kanton Sarajevo

* Kanton Sarajevo, Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom (KS; 38/14 to 13/25), čl. 6: 'Prava po ovom zakonu ne mogu
  ostvariti osobe koje nisu državljani Bosne i Hercegovine, ukoliko ovim zakonom nije drugačije propisano.'
* State, Zakon o azilu (ZA; 11/16, 16/16), čl. 78 st. 1 tač. g: refugees and foreigners under subsidiary protection have a right to 'socijalnu pomoć'; st. 4: access to
  it 'osigurava Ministarstvo za ljudska prava i izbjeglice BiH'; čl. 81 st. 6: that Ministry lays down by bylaw 'način pristupa i ostvarivanja prava'.
* State, Pravilnik o načinu ostvarivanja prava na socijalnu pomoć osoba kojima je priznata međunarodna zaštita u BiH (P; 43/17, ingested in MH-3313): čl. 7, 8, 10 to 12 list
  the rights and their amounts as shares of the average pay in BiH; čl. 13 st. 1: under the conditions of the legislation of the place of residence 'izuzev onih uslova
  koje prema Zakonu ne mogu ispuniti'; čl. 13 st. 3: not for persons placed in the centre 'Salakovac'; čl. 16 st. 1: 'O pravima iz ovog pravilnika, u prvom stepenu,
  rješava nadležni prvostepeni organ prema mjestu prebivališta/boravišta'; čl. 20: the means 'osiguravaju se u budžetu MLJPI-a'; čl. 24: the cantons 'mogu pružiti
  povoljniji tretman'.

**Why it is no defect.** The state rulebook makes the aid a right of its own: it sets the kinds and amounts, and the state Ministry pays for it. The canton's body decides on
it, but as a body applying the rulebook (P čl. 3, 16). KS čl. 6 denies 'prava po ovom zakonu', the canton's own rights, and says nothing of rights a state act gives. The body
can grant the first and refuse the second (`not_genuine`). Citizenship does not come back in as a condition of the local legislation: P čl. 13 st. 1 leaves out the
conditions these persons cannot meet. The cantons may give more (P čl. 24), and need not.

This is an inference from the rulebook. P čl. 4 gives the aid 'pod istim uslovima kao i državljani BiH'; if that, or ZA čl. 78 itself, gave a right to the canton's own aid,
the two would collide (`conflict_if_right_to_cantonal_aid`).
-/

namespace BihLaw.Findings.Bih3995

open BihLaw

/-- A person asks the centre for social work in Kanton Sarajevo for social aid. -/
structure Applicant where
  citizen : Bool
  /-- refugee status or subsidiary protection recognised by a final decision (ZA čl. 78; P čl. 4) -/
  protectedStatus : Bool
  /-- meets the conditions of the local legislation that such a person can meet: means, work, residence (P čl. 13 st. 1) -/
  meetsConditions : Bool
  /-- placed in the refugee centre 'Salakovac' (P čl. 13 st. 3) -/
  inSalakovac : Bool
  /-- another article of KS gives this right to a non-citizen (čl. 132 st. 3, 148a, 156 st. 2) -/
  otherwiseInLaw : Bool
  deriving Repr

/-- What the body decides. -/
structure Decision where
  /-- grants the aid of the state rulebook, paid by the state Ministry -/
  stateAid : Bool
  /-- grants a right of the cantonal law -/
  cantonalRight : Bool

def asylumLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o azilu", gazette := "Službeni glasnik BiH 11/16, 16/16", article }

def rulebook (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw
    act := "Pravilnik o načinu ostvarivanja prava na socijalnu pomoć osoba kojima je priznata međunarodna zaštita u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 43/17", article }

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom"
    gazette := "Službene novine Kantona Sarajevo 38/14 (prečišćeni tekst), 38/16, 44/17, 28/18, 52/21, 40/22, 13/25", article }

/-- ZA čl. 78 st. 1 tač. g with the content P gives it: the aid of the rulebook is to be granted. The duty is the body's (P čl. 16 st. 1); ZA čl. 78 is the source of the
right. Exception: P čl. 13 st. 3. -/
def refugeeAid : Norm Applicant Decision :=
  { source := asylumLaw "čl. 78 st. 1 tač. g, st. 4"
    scope := fun s => s.protectedStatus = true ∧ s.meetsConditions = true
    exceptions := [{ source := rulebook "čl. 13 st. 3", holds := fun s => s.inSalakovac = true }]
    deontic := .duty fun _ d => d.stateAid = true }

/-- KS čl. 6 (quoted above): no right of this law for a non-citizen, unless the law says otherwise. -/
def citizensOnly : Norm Applicant Decision :=
  { source := cantonal "čl. 6"
    scope := fun s => s.citizen = false
    exceptions := [{ source := cantonal "čl. 132 st. 3, 148a, 156 st. 2", holds := fun s => s.otherwiseInLaw = true }]
    deontic := .duty fun _ d => d.cantonalRight = false }

/-- In every case the body can grant the state's aid and no right of the cantonal law. -/
theorem not_collide (s : Applicant) : ¬ Collide refugeeAid citizensOnly s :=
  fun h => h.2.2 ⟨true, false⟩ ⟨rfl, rfl⟩

/-- The rejection. -/
theorem not_genuine : ¬ GenuineConflict refugeeAid citizensOnly :=
  fun ⟨s, h⟩ => not_collide s h.1

/-! ## Control: the reading not taken -/

/-- The right read as one to the aid a citizen gets under the cantonal law. -/
def rightToCantonalAid : Norm Applicant Decision :=
  { refugeeAid with deontic := .duty fun _ d => d.cantonalRight = true }

/-- A recognised refugee living in Sarajevo, without income and unable to work. -/
def refugee : Applicant :=
  { citizen := false, protectedStatus := true, meetsConditions := true, inSalakovac := false, otherwiseInLaw := false }

/-- If the state law gave a right to the canton's own aid, the centre could not keep both laws. -/
theorem conflict_if_right_to_cantonal_aid : GenuineConflict rightToCantonalAid citizensOnly := by
  refine ⟨refugee, ⟨⟨⟨rfl, rfl⟩, ?_⟩, ⟨rfl, ?_⟩, fun _ h => Bool.noConfusion (h.1.symm.trans h.2)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  · intro e he h
    cases List.mem_singleton.1 he
    exact Bool.noConfusion h
  · intro e he h
    cases List.mem_singleton.1 he
    exact Bool.noConfusion h

end BihLaw.Findings.Bih3995
