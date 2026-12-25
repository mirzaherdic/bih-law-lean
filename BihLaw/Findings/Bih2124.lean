import BihLaw.Defeasible

/-!
# BIH-2124: no kindergarten subsidy for a child whose household has a craft or company (Kanton Sarajevo Decree čl. 8 vs social protection law čl. 162 st. 2)

Formalized in MH-1562.

Uredba o subvencioniranju boravka djece u predškolskim ustanovama (9/20, 16/21, 22/22, 46/22, 46/23):
* čl. 8: 'Pravo na subvencioniranje boravka ne može ostvariti dijete u čijem domaćinstvu je jedan ili više članova zajedničkog domaćinstva vlasnik
  privrednog društva ili ima registrovanu obrtničku ili srodnu djelatnost, osim ako je privredno društvo u postupku stečaja ili likvidacije.'
* čl. 2 st. 3: the subsidy is 'potpuno ili djelimično oslobađanje od plaćanja cijene boravka', so it is the right of Law čl. 162 st. 2; čl. 5 names the same
  groups, among them tač. h) 'djeca koja se sudskom odlukom povjeravaju na čuvanje i odgoj drugoj osobi'.

Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom (38/14 consolidated, to 13/25):
* čl. 162 st. 2: 'Pravo na oslobađanje troškova boravka djece u predškolskoj ustanovi mogu ostvariti porodice:' and eight groups, the last 'djece koja se
  sudskom odlukom povjeravaju na čuvanje i odgoj drugoj osobi'. No condition on the household's business or income.
* čl. 6, 7, 8: only citizens of BiH, with a year of residence in the canton, who do not have 'isto pravo' by other regulations.
* čl. 22: the bar of Decree čl. 8 in the same words, for the permanent financial assistance only.
* čl. 164: 'Visinu subvencije smještaja djeteta u predškolsku ustanovu, te prava porodica koje smještaju više od jednog djetata kao i druge kriterije
  utvrdit će Vlada Kantona svojim propisom, u skladu sa materijalnim mogućnostima Kantona.'

'Zajedničko domaćinstvo' is an economic community of one or more families (FBiH law on the basics of social protection čl. 5), so the person to whom the
child is entrusted and the child who lives with that person are in one.

**The reading the result rests on** (`Reading`), the same as in BIH-2106 and decided the same way. 'Druge kriterije' in čl. 164 may let the Government say
how much and in what order, or also whom of the Law's groups to leave out. On the second the bar is authorised and nothing collides
(`no_collision_if_authorised`). For the first: čl. 164 speaks of the 'subvencija' of čl. 163, čl. 162 of an 'oslobađanje troškova', and the Law writes this
very bar where it wants it (čl. 22). For the second: the words have no limit, čl. 163 calls the conditions of a right 'kriterije', and čl. 162 says
'mogu ostvariti'. The text does not decide it.
-/

namespace BihLaw.Findings.Bih2124

/-- The groups of Law čl. 162 st. 2, in its order. -/
inductive Group where
  | noParents
  | parentWithDisability
  | careAllowance
  | permanentAssistance
  | childWithDisability
  | intellectualDisabilityInHousehold
  | parentsStudents
  | entrustedByCourt
  deriving Repr, DecidableEq

/-- A child in a kindergarten in Kanton Sarajevo. -/
structure Child where
  /-- the group of čl. 162 st. 2 the child belongs to, if any -/
  group : Option Group
  /-- a member of the common household owns a company -/
  ownsCompany : Bool
  /-- that company is in bankruptcy or liquidation -/
  companyClosing : Bool
  /-- a member of the common household has a registered craft or similar activity -/
  registeredCraft : Bool
  citizen : Bool
  /-- a year of residence in the canton (or a returnee, čl. 7 st. 2) -/
  resident : Bool
  sameRightElsewhere : Bool
  deriving Repr

/-- What čl. 164 leaves to the Government by 'druge kriterije' (as in BIH-2106). -/
inductive Reading where
  /-- how much and how the relief is given; not whom of the Law's groups to leave out -/
  | mannerAndAmount
  /-- also grounds on which a child of the Law's groups gets nothing -/
  | exclusion
  deriving Repr, DecidableEq

def decree : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .bylaw,
    act := "Uredba o subvencioniranju boravka djece u predškolskim ustanovama na području Kantona Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 9/20, 16/21, 22/22, 46/22, 46/23", article := "čl. 8" }

def socialLaw (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law,
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom",
    gazette := "Službene novine Kantona Sarajevo 38/14 (prečišćeni tekst), 38/16, 44/17, 28/18, 52/21, 40/22, 13/25", article }

/-- The household of Decree čl. 8. The exception 'osim ako je privredno društvo u postupku stečaja ili likvidacije' speaks of the company only. -/
def business (c : Child) : Prop :=
  (c.ownsCompany = true ∧ c.companyClosing = false) ∨ c.registeredCraft = true

/-- Decree čl. 8 (quoted above). Conditions: a company or craft in the household. Compliant: no part of the price (in %) is taken off. -/
def bar : Norm Child Nat :=
  { source := decree
    scope := business
    deontic := .duty fun _ percent => percent = 0 }

/-- Čl. 164, on the reading that the Government may leave out a child of the Law's groups: Decree čl. 8 is then such a criterion. -/
def authorised (r : Reading) : Exception Child :=
  { source := socialLaw "čl. 164", holds := fun c => r = .exclusion ∧ business c }

/-- Law čl. 162 st. 2 (quoted above). Conditions: one of its groups. Exceptions: čl. 6, 7, 8 and, on `.exclusion`, čl. 164. Allows ('mogu ostvariti'):
obtaining relief from the costs, in whole or in part, since čl. 164 leaves the amount to the Government. -/
def relief (r : Reading) : Norm Child Nat :=
  { source := socialLaw "čl. 162 st. 2"
    scope := fun c => c.group.isSome = true
    exceptions :=
      [authorised r,
       { source := socialLaw "čl. 6", holds := fun c => c.citizen = false },
       { source := socialLaw "čl. 7", holds := fun c => c.resident = false },
       { source := socialLaw "čl. 8", holds := fun c => c.sameRightElsewhere = true }]
    deontic := .permission fun _ percent => 0 < percent }

/-- A child of the group `g`, a citizen living in Sarajevo for years, in whose household someone has a registered craft. -/
def craftHousehold (g : Group) : Child := ⟨some g, false, false, true, true, true, false⟩

theorem bar_applies (g : Group) : bar.applies (craftHousehold g) :=
  Norm.applies_of_no_exceptions rfl (Or.inr rfl)

theorem relief_applies (g : Group) : (relief .mannerAndAmount).applies (craftHousehold g) := by
  refine ⟨rfl, ?_⟩
  intro e he hh
  simp only [relief, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl | rfl
  · exact Reading.noConfusion hh.1
  · exact Bool.noConfusion hh
  · exact Bool.noConfusion hh
  · exact Bool.noConfusion hh

/-- For a child of any group of čl. 162 st. 2. For `permanentAssistance` the case hardly arises: Law čl. 22 keeps such a household out of the assistance. -/
theorem conflict_at (g : Group) : GenuineConflictAt bar (relief .mannerAndAmount) (craftHousehold g) :=
  ⟨⟨bar_applies g, relief_applies g, 100, (by decide : 0 < 100), (by decide : ¬ 100 = 0)⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The witness in words: a court entrusts a child to an aunt who has a registered craft, and the child lives in her household. The Law lets the family be
freed of the costs of the kindergarten; the Decree says that child cannot have the relief. Bylaw against law, neither yields. -/
theorem conflict : GenuineConflict bar (relief .mannerAndAmount) :=
  ⟨craftHousehold .entrustedByCourt, conflict_at .entrustedByCourt⟩

/-- The Law is the norm to apply (*lex superior*). -/
theorem law_prevails : Prevails (relief .mannerAndAmount) bar (craftHousehold .entrustedByCourt) :=
  (superior_beats_posterior (a := relief .mannerAndAmount) (b := bar) rfl (by decide) (fun h => h) (fun h => h)
    (relief_applies _) (bar_applies _)).2

/-- The other reading of čl. 164: the bar is a criterion the Law allows. Nothing collides, whoever the child is. -/
theorem no_collision_if_authorised (c : Child) : ¬ Collide bar (relief .exclusion) c :=
  fun h => not_collide_of_defeated_right ⟨authorised .exclusion, List.mem_cons_self _ _, rfl, h.1.1⟩ h

/-- Control: a company in bankruptcy, and no craft, is outside čl. 8. -/
theorem no_collision_closing (r : Reading) (g : Group) : ¬ Collide bar (relief r) ⟨some g, true, true, false, true, true, false⟩ := by
  rintro ⟨⟨h | h, _⟩, _⟩
  · exact Bool.noConfusion h.2
  · exact Bool.noConfusion h

end BihLaw.Findings.Bih2124
