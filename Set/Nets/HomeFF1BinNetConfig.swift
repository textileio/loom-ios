import Foundation
import RxSwift

internal struct HomeFF1BinNetConfig: SetNetConfiguration {
  let name = "home_ff_1bin"
  let header = ["predicted_homish"]
  let layers = [6, 6]
  let length = 1
  let activateFunction = "sigmoid"
  let learningRate: Float = 0.01
  let coreFeatureTypes: [FeatureType] = [.placeRankMassPercentile, .placeRankOutboundTransitionsPercentile, .placeRankInboundTransitionsPercentile]
  let dynamicFeatureTypes: [(String, Int)] = []
  let columnMasks: [SetVectorMask] = []
  let startingBiases: [[Float]] = [[26.0559521, -24.7555656, 27.2198811, -15.6794786, -8.15824318, 0.421238571], [-3.60906649, 1.58256137, -3.657552, 0.794294417, 0.538694382, -0.929839015], [0.0759119764]]
  let startingWeights: [[Float]] = [[-12.9181967, -15.2176094, 0.238087058, 11.4372177, 13.7584906, 0.626856804, -13.8006134, -15.5617542, 0.221724376, 7.30572271, 9.104599, 0.270385057, 4.22274208, 4.85015392, 0.613856614, 0.690186083, 1.22243094, 1.33447874], [-6.95885181, 6.18037415, -7.23861074, 2.58141708, -1.57295883, 1.18047214, 4.59123516, -5.68309355, 3.9787097, -2.16902661, 1.0540055, -2.45486188, -7.35309458, 6.93420553, -7.21137285, 2.78471708, -1.91042614, 0.944062889, 2.76373625, -4.19851589, 2.56495881, -1.77078307, 0.350854635, -1.5335263, 2.1245625, -3.28817582, 2.04264474, -1.09749758, 0.267276436, -2.00879025, -1.02961063, -0.17786482, -0.611632824, -0.505758524, -1.04489815, -0.080465436], [5.32414103, -4.24235868, 5.64827681, -3.14552975, -2.66796398, 0.0597390942]]
  let version = 1
  let capabilities: [SetNetCapability] = [.log]

  func interpret(collection: SetFeatureCollection, output: FeatureVector) -> (association: String?, values: [Double])? {
    guard
      let bin = output.first,
      let placeRankMassPercentile = collection.get(byName: "place_rank_mass_percentile"),
      let placeId = placeRankMassPercentile.association
      else { return nil }

    return (placeId, [bin < 0.95 ? 0: 1])
  }
}
