import argparse
from pathlib import Path
import torch
from train_embedding import Encoder
p=argparse.ArgumentParser();p.add_argument("--checkpoint",default="artifacts/muzzle_embedding_best.pt");p.add_argument("--output",default="artifacts/muzzle_embedding.onnx");a=p.parse_args()
c=torch.load(a.checkpoint,map_location="cpu",weights_only=False);m=Encoder(dim=c["embedding_dim"],pretrained=False);m.load_state_dict(c["encoder"]);m.eval();x=torch.randn(1,3,c["image_size"],c["image_size"]);Path(a.output).parent.mkdir(parents=True,exist_ok=True)
torch.onnx.export(m,x,a.output,input_names=["image"],output_names=["embedding"],dynamic_axes={"image":{0:"batch"},"embedding":{0:"batch"}},opset_version=17)
print("Exported",a.output,"; convert to LiteRT and verify parity before Android use.")
