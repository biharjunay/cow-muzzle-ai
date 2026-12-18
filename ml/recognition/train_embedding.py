"""MobileNetV3-small + ArcFace identity embedding trainer.
Data layout: data/muzzle_crops/{train,val}/<cow_id>/*.jpg
"""
import argparse,json,random
from pathlib import Path
import numpy as np,torch
import torch.nn as nn,torch.nn.functional as F
from torch.utils.data import DataLoader
from torchvision import datasets,models,transforms
from tqdm import tqdm

class Encoder(nn.Module):
 def __init__(self,dim=256,pretrained=True):
  super().__init__();w=models.MobileNet_V3_Small_Weights.DEFAULT if pretrained else None;b=models.mobilenet_v3_small(weights=w)
  self.features=b.features;self.pool=nn.AdaptiveAvgPool2d(1);self.projection=nn.Sequential(nn.Flatten(),nn.Linear(b.classifier[0].in_features,dim),nn.BatchNorm1d(dim))
 def forward(self,x):return F.normalize(self.projection(self.pool(self.features(x))),p=2,dim=1)

class ArcFace(nn.Module):
 def __init__(self,dim,classes,scale=30.,margin=.35):
  super().__init__();self.weight=nn.Parameter(torch.empty(classes,dim));nn.init.xavier_uniform_(self.weight);self.scale=scale;self.margin=margin
 def forward(self,e,y):
  c=F.linear(F.normalize(e),F.normalize(self.weight));s=torch.sqrt(torch.clamp(1-c.square(),min=1e-7));phi=c*np.cos(self.margin)-s*np.sin(self.margin);hot=F.one_hot(y,self.weight.shape[0]).float()
  return (hot*phi+(1-hot)*c)*self.scale

def make_tf(size):
 tr=transforms.Compose([transforms.Resize((size,size)),transforms.RandomApply([transforms.ColorJitter(.18,.18,.08,.02)],p=.7),transforms.RandomRotation(7),transforms.ToTensor(),transforms.Normalize((.485,.456,.406),(.229,.224,.225))])
 va=transforms.Compose([transforms.Resize((size,size)),transforms.ToTensor(),transforms.Normalize((.485,.456,.406),(.229,.224,.225))])
 return tr,va

@torch.no_grad()
def evaluate(enc,head,loader,device):
 enc.eval();head.eval();loss=correct=total=0
 for x,y in loader:
  x,y=x.to(device),y.to(device);logits=head(enc(x),y);loss+=F.cross_entropy(logits,y,reduction="sum").item();correct+=(logits.argmax(1)==y).sum().item();total+=y.numel()
 return loss/max(total,1),correct/max(total,1)

def main():
 p=argparse.ArgumentParser();p.add_argument("--data",default="data/muzzle_crops");p.add_argument("--output",default="artifacts");p.add_argument("--epochs",type=int,default=30);p.add_argument("--batch-size",type=int,default=16);p.add_argument("--image-size",type=int,default=224);p.add_argument("--embedding-dim",type=int,default=256);p.add_argument("--lr",type=float,default=1e-3);p.add_argument("--workers",type=int,default=0);a=p.parse_args()
 random.seed(42);np.random.seed(42);torch.manual_seed(42);out=Path(a.output);out.mkdir(parents=True,exist_ok=True);tr,va=make_tf(a.image_size)
 train=datasets.ImageFolder(Path(a.data)/"train",transform=tr);valid=datasets.ImageFolder(Path(a.data)/"val",transform=va)
 if train.class_to_idx!=valid.class_to_idx:raise ValueError("Train and val must contain the same cow-ID folders.")
 if len(train.classes)<2:raise ValueError("At least two cow identities are required.")
 dev=torch.device("cuda" if torch.cuda.is_available() else "cpu");tl=DataLoader(train,batch_size=a.batch_size,shuffle=True,num_workers=a.workers);vl=DataLoader(valid,batch_size=a.batch_size,shuffle=False,num_workers=a.workers)
 enc=Encoder(a.embedding_dim).to(dev);head=ArcFace(a.embedding_dim,len(train.classes)).to(dev);opt=torch.optim.AdamW(list(enc.parameters())+list(head.parameters()),lr=a.lr,weight_decay=1e-4);sched=torch.optim.lr_scheduler.CosineAnnealingLR(opt,T_max=a.epochs);best=-1
 for ep in range(a.epochs):
  enc.train();head.train();running=0
  for x,y in tqdm(tl,desc=f"Epoch {ep+1}/{a.epochs}"):
   x,y=x.to(dev),y.to(dev);opt.zero_grad(set_to_none=True);loss=F.cross_entropy(head(enc(x),y),y);loss.backward();opt.step();running+=loss.item()
  vl_loss,acc=evaluate(enc,head,vl,dev);sched.step();print(f"epoch={ep+1} train_loss={running/max(len(tl),1):.4f} val_loss={vl_loss:.4f} closed_set_val_acc={acc:.4f}")
  if acc>best:
   best=acc;torch.save({"encoder":enc.state_dict(),"head":head.state_dict(),"class_to_idx":train.class_to_idx,"embedding_dim":a.embedding_dim,"image_size":a.image_size,"mean":[.485,.456,.406],"std":[.229,.224,.225]},out/"muzzle_embedding_best.pt")
   (out/"class_to_idx.json").write_text(json.dumps(train.class_to_idx,indent=2))
 print("Best closed-set validation accuracy:",best,"(not open-set accuracy; calibrate Unknown rejection separately)")
if __name__=="__main__":main()
