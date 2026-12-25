import BihLaw.Defeasible

/-!
# BIH-1871, second formalization (cross-check, MH-1707)

The conduct is the language and script in which the name of an institution (ustanova) is written and entered in the
court register (čl. 16, 23).

* Kanton 10, Zakon o ustanovama čl. 22 st. 1: "Naziv ustanove mora biti na službenom jeziku i latiničnom pismu." It
  covers every institution, whoever founded it (čl. 5, 7) and whatever its activity. Its second sentence
  lets a name contain single foreign words; that concerns words, not the script. čl. 22 st. 2 gives an institution
  founded for a national or ethnic community or minority a bilingual name: "dvojezični naziv i to na hrvatskom jeziku, ispisan latiničnim pismom i jeziku i pismu te nacionalne i etničke zajednice ili manjine".
  It is written as an exception, for every such institution (the reading least favourable to a conflict).
* Constitution of the Federation, čl. I.6 st. 1: "Službeni jezici Federacije Bosne i Hercegovine su: bosanski jezik,
  hrvatski jezik i srpski jezik. Službena pisma su latinica i ćirilica." Read as a permission: a public body in the
  Federation may use any official language in either official script. It obliges nobody to use both. It binds the cantons
  too: each of them "djelovat će u skladu sa ovim ustavom" (čl. V.1 a), and the Constitutional Court of the Federation
  measured cantons' official languages by čl. I.6 (U-48/17, recorded in the `meta.json` of the constitution of
  Zapadnohercegovački kanton).

An official script is a script of public bodies. So the permission is given only to institutions founded by the canton
or a municipality to carry out an activity as a public service (čl. 6, 7 st. 1 items 1 and 2), not to those of private
founders: `no_collision_private` shows that nothing collides there on this reading.

Left out of the model, in both norms alike: branches (čl. 27) and communities of institutions (čl. 61), to which the
rules on names apply 'na odgovarajući način', and a name written in both scripts at once.

Written from the articles in `corpus/`, without sight of the first module or the finding's explanation.
-/

namespace BihLaw.Findings.Bih1871CrossCheck

open BihLaw

inductive Language where
  | bosanski | hrvatski | srpski
  /-- not official -/
  | drugi
  deriving DecidableEq, Repr

inductive Script where
  | latinica | cirilica | drugo
  deriving DecidableEq, Repr

def Language.official : Language → Bool
  | .drugi => false
  | _ => true

def Script.official : Script → Bool
  | .drugo => false
  | _ => true

/-- Who founds the institution (čl. 7 st. 1). -/
inductive Founder where
  | canton | municipality
  /-- another natural or legal person, alone or together with a municipality (items 3 and 4) -/
  | other
  deriving DecidableEq, Repr

/-- An institution of the canton whose name is being fixed. -/
structure Situation where
  founder : Founder
  /-- its activity is carried out as a public service ('kao javna služba', čl. 6) -/
  publicService : Bool
  /-- founded to protect and promote the education, culture and information of members of a national or ethnic
  community or minority (čl. 22 st. 2) -/
  forCommunity : Bool
  deriving DecidableEq, Repr

/-- The name as written. -/
structure Name where
  language : Language
  script : Script
  deriving DecidableEq, Repr

/-- A public body: founded by the canton or a municipality, for a public service. -/
def Situation.isPublic (s : Situation) : Bool :=
  s.founder != .other && s.publicService

def zakon (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o ustanovama"
    gazette := "Narodne novine Hercegbosanske županije 10/98", article }

def ustav (article : String) : Source :=
  { jurisdiction := .fbih, rank := .constitution, act := "Ustav Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08"
    article }

/-- čl. 22 st. 2: an institution of a national or ethnic community or minority may have a bilingual name. -/
def communityName : Exception Situation where
  source := zakon "čl. 22 st. 2"
  holds s := s.forCommunity = true

/-- Čl. 22 st. 1. No condition beyond being an institution under the law. Duty: the name is in an official language and
in the Latin script. The article says 'na službenom jeziku' without naming the language; any of the three is let through
here, so the collision rests on the script alone. In force since 11 July 1998 (čl. 74). -/
def latinName : Norm Situation Name where
  source := zakon "čl. 22 st. 1"
  enacted := 19980711
  scope _ := True
  exceptions := [communityName]
  deontic := .duty fun _ n => n.language.official = true ∧ n.script = .latinica

/-- Čl. I.6 st. 1. Condition: a public body in the Federation. Permission: any official language in either official
script. -/
def officialScripts : Norm Situation Name where
  source := ustav "čl. I.6 st. 1"
  scope s := s.isPublic = true
  deontic := .permission fun _ n => n.language.official = true ∧ n.script.official = true

/-- Two legal orders, and neither text gives way to the other. The Constitution stands above cantonal law; that names
the norm to apply and does not remove the defect. -/
theorem unsettled : ¬ Settled officialScripts latinName ∧ ¬ Settled latinName officialScripts :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- The two collide for every public institution not founded for a community or minority, whichever official language
its Cyrillic name is in. -/
theorem conflict_at {s : Situation} (hp : s.isPublic = true) (hc : s.forCommunity = false) (l : Language)
    (hl : l.official = true) : GenuineConflictAt officialScripts latinName s := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl hp, ⟨trivial, ?_⟩, ⟨l, .cirilica⟩, ⟨hl, rfl⟩, ?_⟩, unsettled⟩
  · intro e he hs
    cases List.mem_singleton.mp he
    have hs' : s.forCommunity = true := hs
    rw [hc] at hs'
    cases hs'
  · intro h
    cases h.2

/-- Witness: a municipality of the canton founds a public institution (a library open to everybody) and gives it a name
in Serbian, written in Cyrillic. It is an institution under the law, so čl. 22 st. 1 wants the Latin script; it is a
public body in the Federation, where Cyrillic is an official script (čl. I.6 st. 1). -/
theorem conflict : GenuineConflict officialScripts latinName :=
  ⟨⟨.municipality, true, false⟩, conflict_at rfl rfl .srpski rfl⟩

/-- The script alone is enough: a name in Croatian, in Cyrillic, of an institution the canton founds. -/
theorem conflict_croatian : GenuineConflict officialScripts latinName :=
  ⟨⟨.canton, true, false⟩, conflict_at rfl rfl .hrvatski rfl⟩

/-- Control: for an institution of a private founder the permission, as read here, does not apply. -/
theorem no_collision_private {s : Situation} (h : s.founder = .other) : ¬ Collide officialScripts latinName s := by
  intro hc
  have hp : s.isPublic = true := hc.1.1
  simp [Situation.isPublic, h] at hp

/-- Control: an institution founded for a community or minority is outside čl. 22 st. 1 as read here. -/
theorem no_collision_community {s : Situation} (h : s.forCommunity = true) : ¬ Collide officialScripts latinName s :=
  not_collide_of_defeated_right ⟨communityName, List.mem_singleton.mpr rfl, h⟩

end BihLaw.Findings.Bih1871CrossCheck
