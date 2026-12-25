from lightfm import LightFM

def train_lightfm_model(interactions):
    model = LightFM(loss='warp')
    model.fit(interactions, epochs=30, num_threads=2)
    return model
