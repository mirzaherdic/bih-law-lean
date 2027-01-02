import BihLaw.Defects

/-!
# BIH-2809: the fine of a legal person that does not issue the control stamp of a veterinary medicine, which since 70/08 only the Ministry issues

Formalized in MH-1992. Zakon o lijekovima koji se upotrebljavaju u veterinarstvu, Službene novine Federacije BiH 15/98, 70/08 (amendments applied in `corpus/`, no official consolidated text).
* čl. 59 st. 1: 'Novačnom kaznom … kaznit će se za prekršaj pravno lice ako: … 8. ne izda markicu koju kontrolisani lijek mora nostiti (član 39.).'
* čl. 39 st. 1: 'Ministarstvo prije stavljanja lijeka u promet izdaje markicu, koja mora biti na svakom pakovanju.' 70/08 čl. 13 wrote this article anew; the old one began 'Pravno lice koje vrši'. 70/08 čl. 20 changed other items of
  čl. 59 and left item 8.
* čl. 2 st. 2 item 9: 'ministarstvo' is the Federal Ministry of Agriculture, Water Management and Forestry. Čl. 40a says on what basis the stamp is issued and names no other issuer.

**The reading.** An item that fines an omission needs a breach of the duty in the article it cites, as in BIH-1632 and BIH-1702: every item of čl. 59 but item 4, which names its article in the text, cites one in brackets; liability presupposes
'izvršenu ili propuštenu protivpravnu skrivljenu radnju', and an omission is committed when the offender 'bio dužan raditi' (Zakon o prekršajima, Službene novine Federacije BiH 63/14, 19/25, čl. 2 st. 2, čl. 13). Not taken: that it is enough that a
legal person issued no stamp, whether or not it had to (`live_on_words_alone`).

**The Ministry is no 'pravno lice' here.** It is a body of the Federation, which cannot be liable for a misdemeanour (Zakon o prekršajima čl. 10). The law on the organisation of administration (35/05) sets 'organi uprave' beside 'pravna lica'
(čl. 1, 103) and lets the founding act give the quality of a legal person to an 'upravna organizacija' (čl. 34 st. 4); it says nothing of the kind of ministries. An inference: with the Ministry as a legal person the item has cases
(`live_if_ministry_is_legal_person`).

**Who places the medicine on the market** owes that the stamp is on the package ('mora biti na svakom pakovanju'), not that it is issued. Item 8 says 'ne izda'. Read as a fine for selling without the stamp the item has cases
(`live_if_about_marketing`); not taken, against its verb. Čl. 38 st. 2 item 4 has the authorised legal person record the number of stamps 'izdatih nakon ispitivanja', without saying that it issues them.
-/

namespace BihLaw.Findings.Bih2809

/-- Who could have failed to issue the stamp. -/
inductive Actor where
  | ministry
  /-- the legal person that did the control -/
  | controller
  /-- the manufacturer, importer or trader that places the medicine on the market -/
  | marketer
  deriving Repr, DecidableEq

/-- A controlled medicine goes on the market. -/
structure Case where
  actor : Actor
  /-- The actor issued the stamp. -/
  issued : Bool
  deriving Repr, DecidableEq

/-- Čl. 39 st. 1 in force: the Ministry issues the stamp. -/
def owesStamp : Actor → Prop
  | .ministry => True
  | _ => False

/-- 'pravno lice', as read above. -/
def isLegalPerson : Actor → Prop
  | .ministry => False
  | _ => True

/-- Čl. 59 st. 1 item 8, with who is a legal person and who owes the stamp as parameters. Conditions encoded: the offender is a legal person; it did not issue the stamp of a controlled medicine (every case); the omission breaches the article the
item cites. No exception is written elsewhere. Conduct: whether it is fined. `enacted`: the eighth day after 28 April 1998 (čl. 65); 70/08 did not touch the item. -/
def offence (legalPerson : Actor → Prop) (owes : Actor → Prop) : Norm Case Bool :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o lijekovima koji se upotrebljavaju u veterinarstvu",
        gazette := "Službene novine Federacije BiH 15/98, 70/08", article := "čl. 59 st. 1" }
    enacted := 19980506
    scope := fun s => legalPerson s.actor ∧ s.issued = false ∧ owes s.actor
    deontic := .duty fun _ fined => fined = true }

/-- The item as it stands beside the čl. 39 of 70/08. -/
def item : Norm Case Bool := offence isLegalPerson owesStamp

/-- The only one who owes the stamp is the Ministry, and it is no legal person, so the item has no case. -/
theorem defect : DeadRule item := by
  intro ⟨a, _⟩ ⟨hp, _, ho⟩
  cases a
  · exact hp
  · exact ho
  · exact ho

/-- Control: with the duty on the legal person that did the control, as the opening words of the old čl. 39 have it, the item is live. 70/08 killed it. -/
theorem live_if_controller_owes : ¬ DeadRule (offence isLegalPerson fun a => a = .controller) :=
  not_deadRule_of_scope (s := ⟨.controller, false⟩) ⟨trivial, rfl, rfl⟩

/-- Reading not taken: the words alone, without a duty behind the omission. -/
theorem live_on_words_alone : ¬ DeadRule (offence isLegalPerson fun _ => True) :=
  not_deadRule_of_scope (s := ⟨.marketer, false⟩) ⟨trivial, rfl, trivial⟩

/-- Reading not taken: the Ministry counted as a legal person. -/
theorem live_if_ministry_is_legal_person : ¬ DeadRule (offence (fun _ => True) owesStamp) :=
  not_deadRule_of_scope (s := ⟨.ministry, false⟩) ⟨trivial, rfl, trivial⟩

/-- Reading not taken: the item as a fine for placing the medicine on the market without the stamp. -/
theorem live_if_about_marketing : ¬ DeadRule (offence isLegalPerson fun a => a = .marketer) :=
  not_deadRule_of_scope (s := ⟨.marketer, false⟩) ⟨trivial, rfl, rfl⟩

end BihLaw.Findings.Bih2809
