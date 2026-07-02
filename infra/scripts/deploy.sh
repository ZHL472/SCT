#!/bin/bash
set -euo pipefail

ENV=${1:-staging}
TAG=${2:-latest}
REGISTRY="registry.cn-wuhan.aliyuncs.com/kyk"
SERVICES="gateway order-service scheduler-service user-service file-service message-service"

echo "=== Deploying to $ENV with tag $TAG ==="

for svc in $SERVICES; do
    echo ">>> Building $svc..."
    docker build -t $REGISTRY/$svc:$TAG ./services/$svc
    docker push $REGISTRY/$svc:$TAG
done

echo ">>> Applying k8s manifests..."
kubectl apply -k infra/k8s/overlays/$ENV

for svc in $SERVICES; do
    kubectl set image deployment/$svc $svc=$REGISTRY/$svc:$TAG
    kubectl rollout status deployment/$svc --timeout=120s
done

echo "=== Deploy complete ==="
