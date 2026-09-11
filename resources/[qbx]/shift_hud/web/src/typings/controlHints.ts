export type ControlHintSegment = {
  key: string;
  label: string;
};

export type ControlHintsStore = {
  open: boolean;
  segments: ControlHintSegment[];
};
