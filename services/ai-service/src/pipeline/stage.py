from abc import ABC, abstractmethod


class PipelineStage(ABC):
    @abstractmethod
    def execute(self, payload: dict) -> dict:
        ...
