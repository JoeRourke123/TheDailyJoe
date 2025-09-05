from abc import ABC, abstractmethod

class StoryGeneratorBase(ABC):
    @abstractmethod
    def generate(self):
        pass

    @abstractmethod
    def build(self) -> str:
        pass
