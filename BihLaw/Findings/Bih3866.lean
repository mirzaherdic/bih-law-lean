import BihLaw.Defeasible

/-!
# BIH-3866: Independent social work in RS by a person against whom criminal proceedings are running for an offence punishable by up to five years: not allowed while they run (Zakon o socijalnoj zaštiti čl. 124 st. 2) vs consequences of proceedings begin only with the convicting judgment (RS Zakon o krivičnom postupku čl. 18)

Formalized in MH-2588, on the model of BIH-3312 (one legal order) and BIH-3426 (a bar that names only running proceedings). Proved on the literal reading; the finding stays a candidate, because the text allows readings on which nothing collides.

* Zakon o socijalnoj zaštiti RS (37/12, in force 5. 5. 2012; no amendment touched these articles) čl. 124 st. 2: 'Poslove iz člana 123. ovog zakona ne može obavljati lice protiv koga se vodi krivični postupak ili koje je pravosnažno osuđeno za krivično djelo.'
  Čl. 123: 'Samostalno obavljanje poslova socijalne zaštite kao profesionalne djelatnosti obuhvata poslove savjetovališta i specijalističkih socijalnih usluga.' Čl. 124 st. 1: the conditions for doing this work. Čl. 125 st. 2: the minister approves it.
* Čl. 129 g: the approval ends by force of law if its holder 'bude pravosnažnom sudskom presudom osuđeno za krivično djelo koje je predstavljalo prepreku za dobijanje odobrenja za rad'. No article ends or suspends it because proceedings are running.
* Zakon o krivičnom postupku RS ("ZKP", 53/12, 11. 6. 2012, in force on the eighth day, 19. 6. 2012) čl. 18: 'Када је прописано да покретање кривичног поступка има за посљедицу ограничење одређених права, ове посљедице, ако овим законом није другачије
  одређено, наступају потврђивањем оптужнице, а за кривична дјела за која је прописана као главна казна новчана казна или затвор до пет година - од дана када је донесена осуђујућа пресуда, без обзира на то да ли је постала правоснажна.'
* ZKP čl. 2 st. 2: before a final judgment the accused may be limited in rights 'само под условима које одређује овај закон'.

**Is the bar a 'ограничење одређених права'?** Read so (`Reading.anyRight`), as decided for the FBiH twins (BIH-3299). The RS criminal code uses the words alike: among the consequences of a conviction it counts the end of an occupation, the taking of approvals and
the ban on acquiring them (čl. 87 st. 1 tač. 2, 3, st. 2 tač. 4), and convicted persons have all rights 'osim onih koja su im ograničena … usljed nastupanja pravne posljedice osude' (čl. 89 st. 4). It is an inference. If the bar is only a condition of the
profession, nothing collides (`no_conflict_if_condition_of_profession`).

**Two readings the text leaves open**, each with no collision:
* *Čl. 18 gives the first day.* Čl. 124 st. 2 names no day and no stage of the proceedings, and čl. 18 is written for just such a rule. Read together, the bar begins on the day čl. 18 gives (`no_collision_if_zkp_sets_the_day`). This keeps BIH-3424 and 3426
  candidates. Against it: 'се води' describes a present state, and the final conviction has its own limb.
* *The bar works only when the approval is asked for.* Čl. 129 mirrors the conditions of čl. 124, but of its st. 2 only the final conviction, and calls it a 'prepreku za dobijanje odobrenja'. Then a worker with an approval is not touched
  (`no_conflict_for_holder_if_only_obstacle_to_approval`), and an applicant still is (`conflict_applicant`). Against it: st. 2 says 'ne može obavljati', not that no approval is given.

**Priority.** One legal order, one rank, no clause. *Posterior* points to the ZKP. *Specialis* points to čl. 124 if the times of čl. 18 are what it orders ('наступају'), so stand in the conduct (`unsettled`, as in BIH-3312). If they are put among its
conditions, or if its limb on lesser offences is taken as a rule of its own, the conditions cross and the later ZKP prevails (`settled_if_time_is_condition`, `settled_if_lesser_offences_alone`): then the pair is no finding.
-/

namespace BihLaw.Findings.Bih3866

/-- A person who meets čl. 124 st. 1 and wants to do, or does, independent social work, or someone else against whom proceedings run under the ZKP. -/
structure Person where
  /-- the work is that of čl. 123 -/
  independentSocialWork : Bool
  /-- already has the minister's approval (čl. 125 st. 2) -/
  approved : Bool
  /-- criminal proceedings are running ('se vodi') -/
  running : Bool
  indictmentConfirmed : Bool
  /-- the convicting judgment is given, final or not -/
  convicted : Bool
  /-- the longest prison term prescribed for the offence, in months; 0 where a fine is the only main punishment -/
  maxPrisonMonths : Nat
  detained : Bool
  /-- banned by the court from certain activities (ZKP čl. 185 st. 1 tač. a) -/
  restrictedByCourt : Bool
  /-- another provision attaches a limitation of rights to these proceedings -/
  otherLimitation : Bool
  /-- a ground against the work outside the proceedings (a final conviction, a missing condition of čl. 124 st. 1, inspection) -/
  otherGround : Bool
  deriving Repr

/-- What the ministry decides on the work. -/
inductive Decision where
  | allow
  | barBecauseOfProceedings
  | barOnOtherGround
  deriving DecidableEq, Repr

/-- What čl. 18 covers. -/
inductive Reading where
  /-- every right another act closes or takes away because of the proceedings (the reading taken) -/
  | anyRight
  /-- not čl. 124: a condition of the profession -/
  | outside
  deriving DecidableEq, Repr

/-- The conditions of čl. 124 st. 2, first limb. -/
def Barred (s : Person) : Prop := s.independentSocialWork = true ∧ s.running = true

def socialSource : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o socijalnoj zaštiti", gazette := "Službeni glasnik Republike Srpske 37/12, 90/16, 94/19, 42/20, 36/22, 59/26", article := "čl. 124 st. 2" }

def zkpSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Закон о кривичном поступку Републике Српске", gazette := "Službeni glasnik Republike Srpske 53/12, 91/17, 66/18, 15/21", article }

/-- A bar on the work in the cases `case`. Compliant: the person is not let work, because of the proceedings or on another ground that is given. -/
def barIn (case : Person → Prop) : Norm Person Decision :=
  { source := socialSource, enacted := 20120505, scope := case
    deontic := .duty fun s d => d = .barBecauseOfProceedings ∨ (d = .barOnOtherGround ∧ s.otherGround = true) }

/-- Čl. 124 st. 2 (quoted above), first limb. Conditions: the work of čl. 123; criminal proceedings are running, for any offence, at any stage. -/
def bar : Norm Person Decision := barIn Barred

/-- When consequences of the proceedings have begun (čl. 18). Up to five years or a fine: with the convicting judgment. Otherwise: with the confirmation of the indictment. -/
def begun (s : Person) : Bool :=
  if s.maxPrisonMonths ≤ 60 then s.convicted else s.indictmentConfirmed

/-- 'Ако овим законом није другачије одређено': detention, and the court's ban on activities. -/
def otherwiseInZkp : Exception Person :=
  { source := zkpSource "čl. 185 st. 1 tač. a", holds := fun s => s.detained = true ∨ s.restrictedByCourt = true }

/-- 'Када је прописано да …': by čl. 124 (unless it is outside čl. 18) or by another provision. -/
def LimitationPrescribed (r : Reading) (s : Person) : Prop := (r = .anyRight ∧ Barred s) ∨ s.otherLimitation = true

/-- ZKP čl. 18 (quoted above). Condition: a limitation of rights is prescribed as a consequence of the proceedings. Compliant: no bar because of the proceedings before its time. -/
def notBefore (r : Reading) : Norm Person Decision :=
  { source := zkpSource "čl. 18", enacted := 20120619, scope := LimitationPrescribed r, exceptions := [otherwiseInZkp]
    deontic := .duty fun s d => begun s = true ∨ ¬ (r = .anyRight ∧ d = .barBecauseOfProceedings) }

/-- Every case of čl. 124 st. 2 in which the time of čl. 18 has not come, no court measure is in force and no other ground is given. -/
theorem collision {case : Person → Prop} {s : Person} (hc : case s) (hs : Barred s) (hb : begun s = false) (hd : s.detained = false) (hr : s.restrictedByCourt = false) (ho : s.otherGround = false) :
    Collide (barIn case) (notBefore .anyRight) s :=
  ⟨Norm.applies_of_no_exceptions rfl hc,
    ⟨Or.inl ⟨rfl, hs⟩, fun e he => by
      cases List.mem_singleton.1 he
      exact fun hx => hx.elim (fun h => Bool.false_ne_true (hd.symm.trans h)) (fun h => Bool.false_ne_true (hr.symm.trans h))⟩,
    fun _ ⟨h1, h2⟩ => h2.elim (fun h => Bool.false_ne_true (hb.symm.trans h)) fun h =>
      h1.elim (fun x => h ⟨rfl, x⟩) fun x => Bool.false_ne_true (ho.symm.trans x.2)⟩

/-- The indictment of a social worker with an approval is confirmed for a bodily injury (Krivični zakonik RS čl. 131 st. 1, 'novčanom kaznom ili kaznom zatvora do jedne godine'). No detention, court ban, judgment or other ground. -/
def witness : Person :=
  { independentSocialWork := true, approved := true, running := true, indictmentConfirmed := true, convicted := false, maxPrisonMonths := 12
    detained := false, restrictedByCourt := false, otherLimitation := false, otherGround := false }

/-- The same person asking for the approval. -/
def applicant : Person := { witness with approved := false }

/-- Someone in another line of work, to whose proceedings another provision attaches a limitation. -/
def outsider : Person := { witness with independentSocialWork := false, otherLimitation := true }

/-- A bar no wider than čl. 124 st. 2 is the earlier special rule, čl. 18 the later general one: neither is settled. -/
theorem unsettled_of {case : Person → Prop} (h : ∀ s, case s → Barred s) : ¬ Settled (barIn case) (notBefore .anyRight) ∧ ¬ Settled (notBefore .anyRight) (barIn case) :=
  unsettled_specialis_posterior ⟨rfl, rfl, fun s hs => Or.inl ⟨rfl, h s hs⟩, outsider, Or.inr rfl, fun hs => Bool.false_ne_true (h _ hs).1⟩
    ⟨rfl, rfl, (by decide : "Закон о кривичном поступку Републике Српске" ≠ "Zakon o socijalnoj zaštiti"), (by decide : 0 < 20120505), (by decide : 20120505 < 20120619)⟩

theorem unsettled : ¬ Settled bar (notBefore .anyRight) ∧ ¬ Settled (notBefore .anyRight) bar := unsettled_of fun _ h => h

/-- The witness in words: a social worker runs a counselling service with the minister's approval. An indictment against them for a bodily injury, punishable by a fine or up to one year, is confirmed; there is no judgment, no detention and no ban by the court.
Čl. 124 st. 2 bars the work because proceedings are running; under ZKP čl. 18 such a consequence begins only on the day of the convicting judgment. -/
theorem conflict : GenuineConflict bar (notBefore .anyRight) :=
  ⟨witness, collision ⟨rfl, rfl⟩ ⟨rfl, rfl⟩ rfl rfl rfl rfl, unsettled⟩

/-! ## Controls -/

/-- The bar as an obstacle to the approval only. -/
def obstacle : Norm Person Decision := barIn fun s => Barred s ∧ s.approved = false

/-- An applicant is barred on that reading too, and the conflict stays. -/
theorem conflict_applicant : GenuineConflict obstacle (notBefore .anyRight) :=
  ⟨applicant, collision ⟨⟨rfl, rfl⟩, rfl⟩ ⟨rfl, rfl⟩ rfl rfl rfl rfl, unsettled_of fun _ h => h.1⟩

/-- On that reading nothing collides for a worker who has the approval. -/
theorem no_conflict_for_holder_if_only_obstacle_to_approval (r : Reading) (s : Person) (h : s.approved = true) : ¬ GenuineConflictAt obstacle (notBefore r) s :=
  fun ⟨⟨ha, _⟩, _⟩ => Bool.false_ne_true (ha.1.2.symm.trans h)

/-- Čl. 18 gives the first day of a bar that names none: nothing collides. -/
theorem no_collision_if_zkp_sets_the_day (r : Reading) (s : Person) : ¬ Collide (barIn fun s => Barred s ∧ begun s = true) (notBefore r) s :=
  fun ⟨ha, _, hc⟩ => hc .barBecauseOfProceedings ⟨Or.inl rfl, Or.inl ha.1.2⟩

/-- The bar is a condition of the profession outside čl. 18: nothing collides. -/
theorem no_conflict_if_condition_of_profession : ¬ GenuineConflict bar (notBefore .outside) :=
  fun ⟨_, h, _⟩ => h.2.2 .barBecauseOfProceedings ⟨Or.inl rfl, Or.inr fun x => Reading.noConfusion x.1⟩

/-- A bar on another ground that is given honours both. -/
theorem no_collision_with_other_ground (r : Reading) (s : Person) (h : s.otherGround = true) : ¬ Collide bar (notBefore r) s :=
  fun ⟨_, _, hc⟩ => hc .barOnOtherGround ⟨Or.inr ⟨rfl, h⟩, Or.inr fun x => Decision.noConfusion x.2⟩

/-- Offences punishable by more than five years: once the indictment is confirmed the laws agree. -/
theorem no_collision_heavier_confirmed (r : Reading) (s : Person) (hy : 60 < s.maxPrisonMonths) (hi : s.indictmentConfirmed = true) : ¬ Collide bar (notBefore r) s :=
  fun ⟨_, _, hc⟩ => hc .barBecauseOfProceedings ⟨Or.inl rfl, Or.inl (by simp [begun, Nat.not_le.2 hy, hi])⟩

/-- Čl. 18 with its times among the conditions: it governs only cases in which the time has not come. -/
def notBeforeTimed : Norm Person Decision :=
  { notBefore .anyRight with
    scope := fun s => LimitationPrescribed .anyRight s ∧ begun s = false
    deontic := .duty fun _ d => d ≠ .barBecauseOfProceedings }

/-- Čl. 18, its limb on lesser offences ('а за кривична дјела …') taken as a rule of its own. -/
def lesserOffences : Norm Person Decision :=
  { notBefore .anyRight with scope := fun s => LimitationPrescribed .anyRight s ∧ s.maxPrisonMonths ≤ 60 }

/-- A later norm of the ZKP that leaves out some case of čl. 124 st. 2 prevails over it. -/
theorem settled_of_crossing {n : Norm Person Decision} (hn : n.source = zkpSource "čl. 18") (he : n.enacted = 20120619) (hy : ∀ src, ¬ n.yields src)
    {t : Person} (ht : Barred t) (hx : ¬ n.scope t) : Settled n bar := by
  refine ⟨⟨.posterior, rfl, by unfold SameOrder; rw [hn]; rfl, by unfold SameRank; rw [hn]; rfl, by rw [hn]; decide, by decide, by rw [he]; decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact hx (hp.2.2.1 t ht)
  | posterior => have h := hp.2.2.2.2; rw [he] at h; exact absurd h (by decide)
  | superior =>
    rcases hp.1 with h | h | h
    · have h2 := h.2; rw [hn] at h2; exact absurd h2 (by decide)
    · exact Jurisdiction.noConfusion h.1
    · exact h
  | express => exact hp.elim (hy _) fun h => h.1

/-- With the times among the conditions, only čl. 124 applies after the convicting judgment: the conditions cross and the later ZKP prevails. -/
theorem settled_if_time_is_condition : Settled notBeforeTimed bar :=
  settled_of_crossing rfl rfl (fun _ h => h) (t := { witness with convicted := true }) ⟨rfl, rfl⟩ (fun h => absurd h.2 (by decide))

/-- The limb on lesser offences leaves out the graver ones, which čl. 124 covers: the same. -/
theorem settled_if_lesser_offences_alone : Settled lesserOffences bar :=
  settled_of_crossing rfl rfl (fun _ h => h) (t := { witness with maxPrisonMonths := 120 }) ⟨rfl, rfl⟩ (fun h => absurd h.2 (by decide))

end BihLaw.Findings.Bih3866
