const VStack = "vstack";
const Button = "button";
const Text = "text";
const HStack = "hstack";
const AsyncImage = "asyncimage";
const Spacer = "spacer";

function _createTextElement(text) {
  return {
    type: "text",
    props: {
      value: text,
      children: []
    }
  };
};

const React = {
    createElement(type, props, ...children) {
      return {
        type: type,
        props: props,
        children: children.flat().map((child) =>
          typeof child === "object" ? child : _createTextElement(child)
        )
      };
    }
};
