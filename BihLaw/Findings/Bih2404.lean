import BihLaw.Defeasible

/-!
# BIH-2404: fine for the competent institution of BiH (law on administrative disputes čl. 83 st. 1) vs BiH cannot be liable for a misdemeanour (state Zakon o prekršajima čl. 15d st. 1)

Formalized in MH-1811. "ZUS": Zakon o upravnim sporovima Bosne i Hercegovine (19/02, 88/07, 83/08, 74/10); "ZP": Zakon o prekršajima (41/07 to 65/20).

* ZUS čl. 83 st. 1: 'Novčanom kaznom od 1.500 do 5.000 KM kaznit će se za prekršaj nadležna institucija: 1) ako po zahtjevu stranke ne donese rješenje u
  predviđenom roku (član 18. stav 2.); 2) ako ne dostavi Sudu sve spise koji se odnose na predmet (član 28. stav 3.); 3) ako ne postupi onako kako je u presudi
  određeno …; 4) …; 5) …'. St. 2 fines the responsible person.
* ZUS čl. 4: 'Institucije Bosne i Hercegovine, u smislu ovog zakona, su: ministarstva Bosne i Hercegovine i njihova tijela, javne agencije, javne korporacije, …
  (u daljem tekstu: nadležna institucija).'
* ZP čl. 15d st. 1: 'Bosna i Hercegovina, Federacija Bosne i Hercegovine, Republika Srpska, Brčko Distrikt Bosne i Hercegovine i kanton ne mogu prekršajno
  odgovarati.' St. 3: this 'ne isključuje mogućnost prekršajne odgovornosti odgovornog lica za taj prekršaj u organima iz st. (1) i (2) ovog člana'.

**Čl. 15d covers a ministry.** (1) Its title and place limit the liability of legal persons (čl. 15a to 15d). A ministry is an 'organ uprave' (Zakon o ministarstvima i
drugim organima uprave BiH čl. 4); that law gives legal personality to administrative organisations (čl. 5 st. 2) and not to ministries. The legal person
behind a ministry is BiH. (2) St. 3 speaks of the misdemeanour committed 'u organima iz st. (1)' and leaves only the responsible person there liable; if the body
itself could be fined, st. 1 would exclude nothing, since the state acts only through its bodies. (3) Čl. 15a st. 3 puts on a par with legal persons subjects without
legal capacity that 'samostalno nastupaju u pravnom prometu'. A ministry that decides in an administrative matter and answers before the Court exercises the
state's public power and does not take part in legal transactions. The other reading, by the letter of st. 1, leaves no collision (`no_collision_if_state_only`).

**An institution that is a legal person of its own**, as the Indirect Taxation Authority (its law, čl. 3 st. 2), is not named in čl. 15d (`no_collision_own_person`).

**No clause.** Unlike the labour law (BIH-2403), čl. 83 does not give way to other laws, and the ZP has no clause on contrary laws.

**Priority.** One legal order and rank. ZUS čl. 83 has the words of 19/02 (in force 2. 8. 2002); čl. 15d is of 36/14 (in force 20. 5. 2014). ZUS čl. 4 lists different
institutions, so its limb on ministries is compared on its own (`docs/method/conflicts.md`, "Two fine ranges for one act"): it covers five omissions of a ministry in
administrative disputes, čl. 15d every misdemeanour of the state. Earlier and special against later and general: unsettled. If the list of čl. 4 were compared
whole, the conditions would cross and čl. 15d, the later rule, would settle the pair (`settled_if_list_whole`).

**The sanction.** ZP čl. 18 knows also a reprimand and a suspended sentence, and the entity law may let the court go below the minimum. Any of them presupposes
liability, so each is counted as honouring čl. 83; the collision remains.
-/

namespace BihLaw.Findings.Bih2404

open BihLaw

/-- Which institution of ZUS čl. 4 is before the court. -/
inductive Institution where
  /-- 'ministarstva Bosne i Hercegovine i njihova tijela', without legal personality of their own -/
  | ministry
  /-- an agency, corporation or organisation that is a legal person of its own -/
  | ownLegalPerson
  deriving DecidableEq, Repr

/-- The misdemeanour, culpably committed and not time-barred. -/
inductive Offence where
  /-- čl. 83 st. 1 tač. 1: no decision on a request to put off enforcement -/
  | noDecisionInTime
  /-- tač. 2: the files are not sent to the Court -/
  | filesNotSent
  /-- tač. 3 to 5: the judgment or order of the Court is not carried out -/
  | judgmentNotCarriedOut
  /-- a misdemeanour of any other law of BiH -/
  | otherLaw
  deriving DecidableEq, Repr

structure Case where
  institution : Institution
  offence : Offence
  deriving DecidableEq, Repr

/-- The decision on the misdemeanour. -/
inductive Decision where
  /-- liable, with a fine in KM -/
  | fined (amount : Nat)
  /-- liable, with a milder sanction (ZP čl. 18) -/
  | milderSanction
  | notLiable
  deriving DecidableEq, Repr

def zusSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o upravnim sporovima Bosne i Hercegovine", gazette := "Službeni glasnik BiH 19/02, 88/07, 83/08, 74/10",
    article := "čl. 83 st. 1, čl. 4" }

/-- What čl. 83 asks of the decision, with every way of mitigation. -/
def sanctioned : Decision → Prop
  | .fined x => x ≤ 5000
  | .milderSanction => True
  | .notLiable => False

/-- ZUS čl. 83 st. 1 for the first limb of čl. 4 (quoted above). Conditions: a ministry or its body; one of the omissions listed. Compliant: it is held liable and
sanctioned. -/
def fineOwed : Norm Case Decision :=
  { source := zusSource
    enacted := 20020802
    scope := fun c => c.institution = .ministry ∧ c.offence ≠ .otherLaw
    deontic := .duty fun _ d => sanctioned d }

/-- ZP čl. 15d st. 1 with st. 3 (quoted above). Condition: BiH acting through a body that is not a legal person of its own; any misdemeanour. Compliant: not held
liable. -/
def notLiable : Norm Case Decision :=
  { source := { jurisdiction := .state, rank := .law, act := "Zakon o prekršajima", gazette := "Službeni glasnik BiH 41/07, 18/12, 36/14, 81/15, 65/20",
                article := "čl. 15d st. 1 i 3" }
    enacted := 20140520
    scope := fun c => c.institution = .ministry
    deontic := .duty fun _ d => d = .notLiable }

theorem collide_every (o : Offence) (h : o ≠ .otherLaw) : Collide fineOwed notLiable ⟨.ministry, o⟩ := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, h⟩, Norm.applies_of_no_exceptions rfl rfl, ?_⟩
  intro d ⟨h1, h2⟩
  have h2 : d = .notLiable := h2
  subst h2
  exact h1

theorem zus_special : PrevailsBy .specialis fineOwed notLiable :=
  ⟨rfl, rfl, fun _ h => h.1, ⟨.ministry, .otherLaw⟩, rfl, fun h => h.2 rfl⟩

theorem zp_later : PrevailsBy .posterior notLiable fineOwed :=
  ⟨rfl, rfl, by show ("Zakon o prekršajima" : String) ≠ _; decide, by decide, by show 20020802 < 20140520; decide⟩

/-- A ministry sued in an administrative dispute does not send the Court the files of the case. The ZUS has the ministry fined for a misdemeanour; the ZP says BiH, whose
body it is, cannot be liable for one. -/
theorem conflict : GenuineConflict fineOwed notLiable :=
  ⟨⟨.ministry, .filesNotSent⟩, collide_every _ (by decide), unsettled_specialis_posterior zus_special zp_later⟩

/-! ## Controls and the readings not taken -/

/-- ZUS čl. 83 st. 1 for every institution of čl. 4 at once. -/
def fineOwedAll : Norm Case Decision := { fineOwed with scope := fun c => c.offence ≠ .otherLaw }

/-- An institution that is a legal person of its own is fined, and čl. 15d says nothing of it. -/
theorem no_collision_own_person (o : Offence) : ¬ Collide fineOwedAll notLiable ⟨.ownLegalPerson, o⟩ :=
  fun h => Institution.noConfusion h.2.1.1

/-- Čl. 15d read by its letter: BiH as such, and none of its institutions. -/
def stateOnly : Norm Case Decision := { notLiable with scope := fun _ => False }

theorem no_collision_if_state_only (c : Case) : ¬ Collide fineOwedAll stateOnly c :=
  fun h => h.2.1.1

/-- With the list of čl. 4 compared whole, neither norm is the narrower and the later one prevails. -/
theorem settled_if_list_whole : Settled notLiable fineOwedAll := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by show ("Zakon o prekršajima" : String) ≠ _; decide, by decide, by show 20020802 < 20140520; decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact Institution.noConfusion (hp.2.2.1 ⟨.ownLegalPerson, .filesNotSent⟩ (fun h => Offence.noConfusion h))
  | posterior => exact absurd hp.2.2.2.2 (by show ¬ 20140520 < 20020802; decide)
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨_, h, _⟩ | h
    · exact absurd h (by show ¬ Rank.Above .law .law; decide)
    · cases h
    · exact h
  | express => exact hp.elim id fun h => h.1

end BihLaw.Findings.Bih2404
