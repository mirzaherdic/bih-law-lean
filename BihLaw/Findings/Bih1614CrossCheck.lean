import BihLaw.Defeasible

/-!
# BIH-1614, cross-check (MH-1482)

Zeničko-dobojski kanton, Zakon o prostornom uređenju i građenju čl. 46 st. 4 (the maker of a planning document puts into
the draft those changes, among the remarks on the preliminary draft, that it considers justified), against the FBiH
Uredba o jedinstvenoj metodologiji za izradu planskih dokumenata čl. 10 st. 3–4 (the maker must enter every remark the
holder of preparation accepted).

Written from the claim and the articles only, before the first formalization was opened.
-/

namespace BihLaw.Findings.Bih1614CrossCheck

open BihLaw

/-- The kinds of planning document (čl. 24 st. 1 of the cantonal law). -/
inductive Document where
  /-- 'prostorni plan', of the canton, of a city or municipality, or of an area of special features -/
  | spatialPlan
  | urbanPlan
  /-- zoning plan, regulation plan, urban project -/
  | detailedPlan
  | parcellation
  deriving DecidableEq

/-- The version of the document a remark was made on. The maker answers it in the next one: 'prednacrt' → 'nacrt' →
'prijedlog'. -/
inductive Version where
  | prednacrt
  | nacrt
  deriving DecidableEq

/-- One remark ('primjedba', 'sugestija') on a planning document in preparation. -/
structure Situation where
  /-- the document is adopted by the canton's assembly or by a city or municipal council of the canton -/
  inCanton : Bool
  document : Document
  /-- the document is amended by the shortened procedure -/
  shortened : Bool
  madeOn : Version
  /-- the holder of preparation ('nosilac pripreme') took a stance on the remark and accepted it -/
  holderAccepted : Bool
  /-- the remark, with the holder's stance, was delivered to the maker ('nosilac izrade') -/
  deliveredToMaker : Bool
  /-- the maker itself considers the change justified ('smatra opravdanim'): the maker's own opinion, a fact -/
  makerFindsJustified : Bool

/-- What the maker does with the remark in the next version. -/
structure Conduct where
  /-- the change is entered in the text and the graphic part -/
  entered : Bool
  /-- the version goes to the holder 'uz odgovarajuće obrazloženje' -/
  explained : Bool

/-- FBiH Uredba čl. 10 st. 3: "Nosioc pripreme plana zauzima stav u pogledu dostavljenih primjedbi i sugestija, kao i
mišljenja Savjeta plana, daje obrazloženje i razloge za neprihvatanje pojedinih primjedbi i sugestija i dostavlja ga
nosiocu izrade plana."
st. 4: "Nosioc izrade plana dužan je unijeti sve prihavćene primjedbe i sugestije u testualni i grafički dio nacrta,
odnosno prijedloga Prostornog plana." (misprints as published)

Conditions: a 'Prostorni plan' (čl. 10 st. 1; for the other documents čl. 8 st. 7 speaks only of the 'prijedlog' and of
remarks on the 'nacrt'), at any level of planning in the Federation (čl. 1), so no condition on the canton; the holder
accepted the remark and delivered its stance to the maker. 'Nacrta, odnosno prijedloga': remarks on the preliminary
draft go into the draft, those on the draft into the proposal, so `madeOn` is free. An amendment follows the same
procedure (čl. 9), so `shortened` is free. The article leaves the maker no judgement on an accepted remark.

No clause of the decree gives way to a cantonal law; `yields` keeps its default. -/
def enterAccepted : Norm Situation Conduct :=
  { source :=
      { jurisdiction := .fbih, rank := .bylaw
        act := "Uredba o jedinstvenoj metodologiji za izradu planskih dokumenata"
        gazette := "Službene novine Federacije BiH 63/04, 50/07, 84/10"
        article := "čl. 10 st. 3–4" }
    enacted := 20041120
    scope := fun s => s.document = .spatialPlan ∧ s.holderAccepted = true ∧ s.deliveredToMaker = true
    deontic := .duty fun _ c => c.entered = true }

def cantonSource : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law
    act := "Zakon o prostornom uređenju i građenju"
    gazette := "Službene novine Zeničko-dobojskog kantona 17/23, 12/26"
    article := "čl. 46 st. 4" }

/-- The conditions of the cantonal rule. čl. 46 st. 3: "Na prednacrt plana nosilac pripreme plana i članovi Savjeta
plana daju eventualne primjedbe, prijedloge i sugestije na predloženi dokument, zauzima se stav i formulišu zaključci sa
preporukama koji se dostavljaju nosiocu izrade."
st. 4: "Nosilac izrade razmatra primjedbe, mišljenja i sugestije na prednacrt, a one izmjene koje smatra opravdanim,
ugrađuje u nacrt planskog dokumenta i dostavlja ga nosiocu pripreme, uz odgovarajuće obrazloženje."

Conditions: a planning document of the canton, of any kind (čl. 24 st. 1 of the cantonal law); a remark on the
preliminary draft, before the maker. St. 4 does not limit itself to the remarks of st. 3 and does not set apart those
the holder accepted. The shortened procedure for amendments (čl. 42 st. 6–7, čl. 50 st. 2–3) goes straight to a
proposal, without a preliminary draft; the one of čl. 49 is only for detailed plans. -/
def CantonScope (s : Situation) : Prop :=
  s.inCanton = true ∧ s.shortened = false ∧ s.madeOn = .prednacrt ∧ s.deliveredToMaker = true

/-- The cantonal rule (čl. 46 st. 4) as a permission: the maker enters the changes it considers justified, and may leave
out the others, giving its reasons. (This is the weaker reading: it lets the maker enter an unjustified change too.)

Čl. 41 st. 1 has planning documents prepared "u skladu sa ovim zakonom" and st. 2 adds: "Postupak pripreme, izrada i
sadržaj planskih dokumenata utvrđen je federalnom Uredbom o jedinstvenoj metodologiji za izradu planskih dokumenata";
čl. 45 st. 7 has the maker keep the document in line with the decree. That applies both texts side by side and does not
say which prevails where they differ, so `yields` stays at its default; it also shows the canton itself holds the decree
binding on the maker. Čl. 45 st. 6 (the maker works in line with the documents the holder delivers) does not turn the
'preporuke' of čl. 46 st. 3 into orders: st. 4 is the rule on them. -/
def enterJustified : Norm Situation Conduct :=
  { source := cantonSource
    enacted := 20231125
    scope := CantonScope
    deontic := .permission fun s c => c.explained = true ∧ (s.makerFindsJustified = true → c.entered = true) }

/-- The stronger reading of the same sentence, as a duty: exactly the changes the maker considers justified go in. -/
def enterOnlyJustified : Norm Situation Conduct :=
  { enterJustified with
    deontic := .duty fun s c => c.explained = true ∧ (c.entered = true ↔ s.makerFindsJustified = true) }

/-- A remark on the preliminary draft of a spatial plan in the canton: the holder accepted it and sent it to the maker;
the maker thinks it wrong. -/
def witness : Situation :=
  { inCanton := true, document := .spatialPlan, shortened := false, madeOn := .prednacrt
    holderAccepted := true, deliveredToMaker := true, makerFindsJustified := false }

/-- Wherever both rules govern and the maker does not find the accepted remark justified, they collide. -/
theorem collide_of_scopes {s : Situation} (hd : enterAccepted.scope s) (hc : CantonScope s)
    (hj : s.makerFindsJustified = false) : Collide enterAccepted enterJustified s := by
  refine ⟨Norm.applies_of_no_exceptions rfl hd, Norm.applies_of_no_exceptions rfl hc,
    ⟨false, true⟩, ⟨rfl, ?_⟩, ?_⟩
  · intro h
    rw [hj] at h
    cases h
  · intro (h : false = true)
    cases h

/-- **The conflict.** In Zeničko-dobojski kanton a member of the plan council remarks on the preliminary draft of a
municipality's spatial plan; the holder of preparation accepts the remark and sends its conclusions to the maker, who
thinks the change wrong. The federal decree obliges the maker to enter it in the draft; the cantonal law lets the maker
leave it out with reasons. The norms belong to two legal orders and neither yields, so no reconciling rule decides. -/
theorem conflict : GenuineConflict enterAccepted enterJustified :=
  ⟨witness, collide_of_scopes ⟨rfl, rfl, rfl⟩ ⟨rfl, rfl, rfl, rfl⟩ rfl,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The conflict does not depend on reading st. 4 as a permission: read as a duty it collides in the same situation. -/
theorem conflict_as_duty : GenuineConflict enterAccepted enterOnlyJustified := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro c ⟨(h1 : c.entered = true), h2⟩
  have h3 : (false : Bool) = true := h2.2.1 h1
  cases h3

/-- Control: when the maker also finds the accepted remark justified, nothing collides. -/
theorem no_collision_when_justified (s : Situation) (h : s.makerFindsJustified = true) :
    ¬ Collide enterAccepted enterJustified s := by
  intro ⟨_, _, c, hp, hn⟩
  exact hn (hp.2 h)

/-- Control: for an urban or detailed plan čl. 10 of the decree does not govern, so nothing collides. -/
theorem no_collision_other_documents (s : Situation) (h : s.document ≠ .spatialPlan) :
    ¬ Collide enterAccepted enterJustified s :=
  fun hc => h hc.1.1.1

end BihLaw.Findings.Bih1614CrossCheck
