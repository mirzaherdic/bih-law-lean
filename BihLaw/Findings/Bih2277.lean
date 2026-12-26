import BihLaw.Defeasible

/-!
# BIH-2277: appointment of the secretary of a municipal council in Kanton 10: by the council (Zakon o lokalnoj samoupravi čl. 17 st. 2) vs by the mayor (Ustav Federacije BiH čl. VI.6 tač. a)

Formalized in MH-2099. Rejected: the secretary of the council is not one of the 'općinski službenici' of čl. VI.6 (`not_genuine`), the reading
taken for Zeničko-dobojski kanton in BIH-1975.

**Is the secretary an 'općinski službenik'?** The Constitution does not define the word. Read as the officials of the municipal administration
the mayor leads, because:
* čl. VI.6 lists the powers of the executive: its officials carry out the policy and the regulations (tač. b) and cooperate with
  the ombudsmen (tač. c). The council is a separate organ (čl. VI.3 st. 1), which adopts its own rules of procedure (čl. VI.5 st. 1);
* the cantonal law repeats the Constitution's words, 'imenovanje i smjenjivanje općinskih službenika' (čl. 23 st. 2 item 5), and has the council
  elect its secretary (čl. 17 st. 2). It sets these officials beside the municipal services the mayor leads ('rukovođenje radom općinskih službi i
  općinskih službenika', item 4; also items 2, 3) and organizes (čl. 24 st. 1), and has the mayor admit 'službenika u općinskim službama za
  upravu' (čl. 24a st. 3). The secretary stands with the council's own organization: 'bira', 'dužnost', as for its chair (čl. 17 st. 1);
* the state Izborni zakon (čl. 2.12 st. 4) names 'sekretar općinskog vijeća' beside, not among, 'osobe profesionalno zaposlene u općinskim
  organima uprave'.

Against it: the word is general and the secretary works professionally. The canton's civil service law (1/14, čl. 10 st. 1 a, 14 st. 2) counts the
secretary of the cantonal Assembly among the civil servants, so election by a representative body does not by itself show that someone is no
official, and that argument of BIH-1975 is not used here. The same law has the body the secretary serves appoint them (čl. 24 st. 2), which
agrees with čl. 17 st. 2. An ordinary law does not interpret the Constitution either way. On the wider reading the conflict stands
(`conflict_if_official`).

**Is the competence exclusive?** Yes: a post is filled by one act of one organ, and čl. VI.6 gives that act to the mayor. So both norms are duties
on the organ that appoints; the rejection does not rest on this point.

Unlike the law of Zeničko-dobojski kanton (čl. 22 item 4), this one does not say who dismisses the secretary, so only the appointment is modelled.
-/

namespace BihLaw.Findings.Bih2277

open BihLaw

/-- A post in a municipality of the canton that is to be filled. -/
inductive Post where
  | councilSecretary
  | administration
  deriving Repr, DecidableEq

/-- The organ that appoints. -/
inductive Organ where
  | council
  | mayor
  deriving Repr, DecidableEq

/-- Ustav čl. VI.6 tač. a: "Općinski načelnik nadležan je za: a) imenovanje i smjenjivanje općinskih službenika". `official` says which posts are
those of 'općinski službenici'. `enacted` is not given; nothing here depends on it. -/
def constitution (official : Post → Prop) : Norm Post Organ :=
  { source := { jurisdiction := .fbih, rank := .constitution, act := "Ustav Federacije Bosne i Hercegovine",
                gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 18/03, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08",
                article := "čl. VI.6 tač. a" }
    enacted := 0
    scope := official
    deontic := .duty fun _ o => o = .mayor }

/-- Cantonal čl. 17 st. 2: "Općinsko vijeće bira, na prijedlog izabranih općinskih vijećnika, tajnika općinskog vijeća koji tu dužnost obavija
profesionalno" ('obavija' as printed). `enacted` is not given; nothing here depends on it. -/
def cantonLaw : Norm Post Organ :=
  { source := { jurisdiction := .canton "10", rank := .law, act := "Zakon o lokalnoj samoupravi",
                gazette := "Narodne novine Hercegbosanske županije 4/98, 13/00, 10/05", article := "čl. 17 st. 2" }
    enacted := 0
    scope := fun p => p = .councilSecretary
    deontic := .duty fun _ o => o = .council }

/-- The reading taken: the 'općinski službenici' are the officials of the administration the mayor leads. -/
def officialOfAdministration (p : Post) : Prop := p = .administration

/-- The wider reading, not taken: everyone who works for the municipality, the council's secretary included. -/
def anyOfficial (_ : Post) : Prop := True

/-- On the reading taken no post falls under both norms. -/
theorem no_common_post (p : Post) :
    ¬ ((constitution officialOfAdministration).applies p ∧ cantonLaw.applies p) :=
  fun h => Post.noConfusion (h.1.1.symm.trans h.2.1)

/-- So the two norms do not conflict. -/
theorem not_genuine : ¬ GenuineConflict (constitution officialOfAdministration) cantonLaw :=
  fun ⟨p, hc, _⟩ => no_common_post p ⟨hc.1, hc.2.1⟩

/-- On the wider reading they would: the secretary's post is to be filled by the mayor and by the council. -/
theorem conflict_if_official : GenuineConflict (constitution anyOfficial) cantonLaw :=
  ⟨.councilSecretary,
    ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl rfl,
      fun _ ho => Organ.noConfusion (ho.1.symm.trans ho.2)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih2277
