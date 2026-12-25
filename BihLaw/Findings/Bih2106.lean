import BihLaw.Defeasible

/-!
# BIH-2106: kindergarten costs of a child with special needs whose household has a craft or company (Kanton Sarajevo Decree čl. 8 vs preschool law čl. 58)

Formalized in MH-1530.

Uredba o subvencioniranju boravka djece u predškolskim ustanovama (9/20, 16/21, 22/22, 46/22, 46/23):
* čl. 8: 'Pravo na subvencioniranje boravka ne može ostvariti dijete u čijem domaćinstvu je jedan ili više članova zajedničkog domaćinstva
  vlasnik privrednog društva ili ima registrovanu obrtničku ili srodnu djelatnost, osim ako je privredno društvo u postupku stečaja ili likvidacije.'
* čl. 2 st. 3: the subsidy is 'potpuno ili djelimično oslobađanje od plaćanja cijene boravka'; čl. 5 tač. e gives it to 'djeca sa invaliditetom'; čl. 14
  st. 3: the Ministry for Labour and Social Policy pays it.

Zakon o predškolskom odgoju i obrazovanju u Kantonu Sarajevo (26/08, 21/09, 33/21, 31/22):
* čl. 58: 'Ministarstvo za rad socijalnu politiku raseljena lica i izbjeglice Kantona Sarajevo, saglasno Zakonu o socijalnoj zaštiti, zaštiti civilnih
  žrtava rata i zaštiti porodice sa djecom sufinansira dio troškova za: … c) djecu sa posebnim potrebama'.

Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom (38/14 consolidated, to 13/25):
* čl. 6 and 7: rights under the law only for citizens of BiH with a residence in the canton of at least a year; čl. 8: not for whoever has 'isto pravo' by other regulations.
* čl. 162 st. 2: 'Pravo na oslobađanje troškova boravka djece u predškolskoj ustanovi mogu ostvariti porodice: … djece sa invaliditetom'.
* čl. 164: 'Visinu subvencije smještaja djeteta u predškolsku ustanovu, te prava porodica koje smještaju više od jednog djetata kao i druge
  kriterije utvrdit će Vlada Kantona svojim propisom, u skladu sa materijalnim mogućnostima Kantona.'
* čl. 22 has the bar of Decree čl. 8 in the same words, for the permanent financial assistance only.

**'Saglasno'.** Čl. 58 sends the reader to the social protection law, so that law's own conditions are taken into it: čl. 6, 7 and 8 as exceptions. The
witness is a child with a disability, whom čl. 162 st. 2 names too, so nothing turns on the groups that only čl. 58 names.

**The reading the result rests on** (`Reading`). 'Druge kriterije' in čl. 164 may let the Government say how much and in what order, or also whom to
leave out. On the second the bar is a condition of the law's own making, čl. 58 'saglasno' takes it in, and nothing collides
(`no_collision_if_authorised`). For the first: čl. 164 speaks of the 'subvencija' of čl. 163, čl. 162 of an 'oslobađanje troškova'; the law writes this very bar
where it wants it (čl. 22); čl. 60 st. 2 of the preschool law has the Ministries fix by criteria the manner and amount, not the persons. For the second:
the words have no limit, čl. 163 calls the conditions of a right 'kriterije', and čl. 162 says 'mogu ostvariti'. The text does not decide it.
-/

namespace BihLaw.Findings.Bih2106

/-- A child who attends a kindergarten in Kanton Sarajevo. -/
structure Child where
  /-- 'djeca sa posebnim potrebama' (čl. 58 tač. c) -/
  specialNeeds : Bool
  /-- 'djeca sa invaliditetom' (čl. 162 st. 2, Decree čl. 5 tač. e) -/
  disability : Bool
  /-- a member of the household owns a company -/
  ownsCompany : Bool
  /-- that company is in bankruptcy or liquidation -/
  companyClosing : Bool
  /-- a member of the household has a registered craft or similar activity -/
  registeredCraft : Bool
  /-- citizen of BiH -/
  citizen : Bool
  /-- a year of residence in the canton before the application (or a returnee, čl. 7 st. 2) -/
  resident : Bool
  /-- the same right is already enjoyed under other regulations -/
  sameRightElsewhere : Bool
  deriving Repr

/-- What čl. 164 of the social protection law leaves to the Government by 'druge kriterije'. -/
inductive Reading where
  /-- how much and how the subsidy is given; not whom of the law's groups to leave out -/
  | mannerAndAmount
  /-- also grounds on which a child of the law's groups gets nothing -/
  | exclusion
  deriving Repr, DecidableEq

def decree : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .bylaw,
    act := "Uredba o subvencioniranju boravka djece u predškolskim ustanovama na području Kantona Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 9/20, 16/21, 22/22, 46/22, 46/23", article := "čl. 8" }

def preschoolLaw : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o predškolskom odgoju i obrazovanju u Kantonu Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 26/08, 21/09, 33/21, 31/22", article := "čl. 58 tač. c" }

def socialLaw (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law,
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom",
    gazette := "Službene novine Kantona Sarajevo 38/14 (prečišćeni tekst), 38/16, 44/17, 28/18, 52/21, 40/22, 13/25", article }

/-- The household Decree čl. 8 names: an owner of a company that is not being closed, or a registered craft. The exception 'osim ako je privredno
društvo u postupku stečaja ili likvidacije' speaks of the company only. -/
def business (c : Child) : Prop :=
  (c.ownsCompany = true ∧ c.companyClosing = false) ∨ c.registeredCraft = true

/-- Decree čl. 8 (quoted above). Conditions: a company or craft in the household. Compliant: the Ministry pays nothing towards the place (KM a month). -/
def bar : Norm Child Nat :=
  { source := decree
    scope := business
    deontic := .duty fun _ paid => paid = 0 }

/-- Čl. 6, 7 and 8 of the social protection law, taken into čl. 58 by 'saglasno'. -/
def ownConditions : List (Exception Child) :=
  [{ source := socialLaw "čl. 6", holds := fun c => c.citizen = false },
   { source := socialLaw "čl. 7", holds := fun c => c.resident = false },
   { source := socialLaw "čl. 8", holds := fun c => c.sameRightElsewhere = true }]

/-- Čl. 164, on the reading that the Government's 'drugi kriteriji' may leave a child out: Decree čl. 8 is then one of them. -/
def authorised (r : Reading) : Exception Child :=
  { source := socialLaw "čl. 164", holds := fun c => r = .exclusion ∧ business c }

/-- Preschool law čl. 58 tač. c (quoted above). Conditions: a child with special needs, one who also has a disability. Exceptions: the social protection
law's own conditions and, on `.exclusion`, the Government's. Compliant: the Ministry pays some part of the costs. -/
def coFinance (r : Reading) : Norm Child Nat :=
  { source := preschoolLaw
    scope := fun c => c.specialNeeds = true ∧ c.disability = true
    exceptions := authorised r :: ownConditions
    deontic := .duty fun _ paid => 0 < paid }

/-- A child with a disability, a citizen living in Sarajevo for years; one parent has a registered craft. -/
def witness : Child := ⟨true, true, false, false, true, true, true, false⟩

theorem coFinance_applies : (coFinance .mannerAndAmount).applies witness := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro e he hh
  simp only [coFinance, ownConditions, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl | rfl
  · exact Reading.noConfusion hh.1
  · exact Bool.noConfusion hh
  · exact Bool.noConfusion hh
  · exact Bool.noConfusion hh

theorem bar_applies : bar.applies witness :=
  Norm.applies_of_no_exceptions rfl (Or.inr rfl)

/-- The witness in words: the preschool law has the Ministry pay a part of the kindergarten costs of a child with special needs; the Decree under which
that Ministry pays gives nothing to a child whose parent has a craft. Bylaw against law, neither yields. -/
theorem conflict : GenuineConflict bar (coFinance .mannerAndAmount) :=
  ⟨witness, ⟨bar_applies, coFinance_applies, fun c h => by have h1 : c = 0 := h.1; have h2 : 0 < c := h.2; omega⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The law is the norm to apply (*lex superior*). -/
theorem law_prevails : Prevails (coFinance .mannerAndAmount) bar witness :=
  (superior_beats_posterior (a := coFinance .mannerAndAmount) (b := bar) rfl (by decide) (fun h => h) (fun h => h)
    coFinance_applies bar_applies).2

/-- The other reading of čl. 164: the bar is a criterion the law allows. Nothing collides, whoever the child is. -/
theorem no_collision_if_authorised (c : Child) : ¬ Collide bar (coFinance .exclusion) c :=
  fun h => not_collide_of_defeated_right ⟨authorised .exclusion, List.mem_cons_self _ _, rfl, h.1.1⟩ h

/-- Control: a company in bankruptcy, and no craft, is outside čl. 8. -/
theorem no_collision_closing (r : Reading) : ¬ Collide bar (coFinance r) ⟨true, true, true, true, false, true, true, false⟩ := by
  rintro ⟨⟨h | h, _⟩, _⟩
  · exact Bool.noConfusion h.2
  · exact Bool.noConfusion h

end BihLaw.Findings.Bih2106
