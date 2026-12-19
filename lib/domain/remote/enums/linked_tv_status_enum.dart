/// A TV as a phone knows it: [waiting] for the owner to accept the phone on
/// the TV, [linked] (its changes reach the TV), [removed] (the TV declined or
/// removed this phone; the phone can only forget it).
enum LinkedTvStatusEnum { waiting, linked, removed }
